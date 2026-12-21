import Foundation
import GRDB

public enum PackError: Error, LocalizedError, Equatable {
    case invalidManifest(String)
    case unsupportedFormat(Int)
    case clientTooOld(required: String)
    case missingDependency(String)
    case hashMismatch(String)
    case missingFile(String)
    case unsafePath(String)
    case validationFailed([String])
    case spaceInsufficient(requiredBytes: Int64, availableBytes: Int64)
    case io(String)

    public var errorDescription: String? {
        switch self {
        case .invalidManifest(let reason): return "课包清单无效：\(reason)"
        case .unsupportedFormat(let v): return "课包数据格式版本 \(v) 暂不支持"
        case .clientTooOld(let required): return "此课包需要更新客户端（最低版本 \(required)）"
        case .missingDependency(let pack): return "缺少依赖课包：\(pack)"
        case .hashMismatch(let path): return "文件校验失败：\(path)"
        case .missingFile(let path): return "缺少必需文件：\(path)"
        case .unsafePath(let path): return "课包内包含不安全路径：\(path)"
        case .validationFailed(let issues): return "课包内容校验失败：\(issues.joined(separator: "；"))"
        case .spaceInsufficient(let required, let available):
            return "空间不足：需要 \(ByteCountFormatter.string(fromByteCount: required, countStyle: .file))，可用 \(ByteCountFormatter.string(fromByteCount: available, countStyle: .file))"
        case .io(let message): return "读写失败：\(message)"
        }
    }
}

public enum PackFormat {
    public static let currentFormatVersion = 2
    public static let manifestName = "pack.json"
    public static let contentName = "content.json"
    public static let databaseName = "english_content.db"
    public static let mediaPrefix = "audio/"
    public static let resourceTypeCourse = "course"
    public static let resourceTypeDictionary = "dictionary"
}

public enum PackBuilder {
    private static let schema = """
    CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT NOT NULL);
    CREATE TABLE resource_pack(
        pack_id TEXT PRIMARY KEY, pack_version TEXT NOT NULL, format_version INTEGER NOT NULL,
        min_client_version TEXT NOT NULL, title TEXT NOT NULL, summary TEXT NOT NULL, license TEXT NOT NULL,
        attribution TEXT NOT NULL, released_at TEXT NOT NULL, content_version_id TEXT NOT NULL,
        resource_type TEXT NOT NULL DEFAULT 'course'
    );
    CREATE TABLE content_version(id TEXT PRIMARY KEY, pack_id TEXT NOT NULL, version TEXT NOT NULL, checksum TEXT NOT NULL, created_at TEXT NOT NULL);
    CREATE TABLE resource_source(id TEXT PRIMARY KEY, title TEXT NOT NULL, organization TEXT NOT NULL, url TEXT, license TEXT NOT NULL, attribution TEXT NOT NULL, notes TEXT);
    CREATE TABLE course(id TEXT PRIMARY KEY, stage TEXT NOT NULL, seq INTEGER NOT NULL, title TEXT NOT NULL, summary TEXT NOT NULL, installed INTEGER NOT NULL DEFAULT 0, kind TEXT NOT NULL DEFAULT 'core');
    CREATE TABLE lesson(
        id TEXT PRIMARY KEY, course_id TEXT NOT NULL, seq INTEGER NOT NULL, title TEXT NOT NULL, goal TEXT NOT NULL,
        objective TEXT NOT NULL, minutes INTEGER NOT NULL, kind TEXT NOT NULL, primary_ability TEXT NOT NULL,
        prereq_json TEXT NOT NULL, teaching_json TEXT NOT NULL, explanation TEXT, exam_tip TEXT, next_hint TEXT, installed INTEGER NOT NULL DEFAULT 1
    );
    CREATE INDEX idx_lesson_course ON lesson(course_id, seq);
    CREATE TABLE knowledge_point(id TEXT PRIMARY KEY, lesson_id TEXT NOT NULL, ability TEXT NOT NULL, title TEXT NOT NULL, difficulty TEXT NOT NULL, kind TEXT NOT NULL DEFAULT 'intent', target_id TEXT);
    CREATE INDEX idx_kp_lesson ON knowledge_point(lesson_id);
    CREATE TABLE word(id TEXT PRIMARY KEY, lemma TEXT NOT NULL, pos TEXT NOT NULL, ipa_us TEXT, ipa_uk TEXT, audio_media_id TEXT, freq_rank INTEGER, review_status TEXT NOT NULL DEFAULT 'published');
    CREATE TABLE word_meaning(id TEXT PRIMARY KEY, word_id TEXT NOT NULL, pos TEXT NOT NULL, cn TEXT NOT NULL, en_gloss TEXT, sense_order INTEGER NOT NULL DEFAULT 1, is_primary INTEGER NOT NULL DEFAULT 1, review_status TEXT NOT NULL DEFAULT 'published');
    CREATE INDEX idx_meaning_word ON word_meaning(word_id);
    CREATE TABLE word_form(id TEXT PRIMARY KEY, word_id TEXT NOT NULL, form TEXT NOT NULL, form_type TEXT NOT NULL);
    CREATE INDEX idx_form_form ON word_form(form);
    CREATE INDEX idx_form_word ON word_form(word_id);
    CREATE TABLE word_phonetic(id TEXT PRIMARY KEY, word_id TEXT NOT NULL, accent TEXT NOT NULL, ipa TEXT NOT NULL, audio_media_id TEXT);
    CREATE TABLE word_keyword(keyword TEXT NOT NULL, meaning_id TEXT NOT NULL, weight INTEGER NOT NULL DEFAULT 1, PRIMARY KEY(keyword, meaning_id));
    CREATE INDEX idx_keyword ON word_keyword(keyword);
    CREATE TABLE phrase(id TEXT PRIMARY KEY, text TEXT NOT NULL, cn TEXT NOT NULL, lesson_id TEXT, word_id TEXT);
    CREATE INDEX idx_phrase_word ON phrase(word_id);
    CREATE TABLE sentence(id TEXT PRIMARY KEY, text TEXT NOT NULL, zh TEXT NOT NULL, lesson_id TEXT, role TEXT NOT NULL, audio_media_id TEXT, source_id TEXT);
    CREATE INDEX idx_sentence_lesson ON sentence(lesson_id);
    CREATE TABLE word_example(id TEXT PRIMARY KEY, word_id TEXT NOT NULL, sentence_id TEXT NOT NULL, meaning_id TEXT, lesson_id TEXT);
    CREATE INDEX idx_word_example_word ON word_example(word_id);
    CREATE TABLE question(
        id TEXT PRIMARY KEY, lesson_id TEXT NOT NULL, knowledge_point_id TEXT NOT NULL, ability TEXT NOT NULL,
        kind TEXT NOT NULL, difficulty TEXT NOT NULL, seq INTEGER NOT NULL, source_family TEXT NOT NULL,
        variant_role TEXT NOT NULL, status TEXT NOT NULL, stem TEXT, payload_json TEXT NOT NULL, rubric_version TEXT NOT NULL
    );
    CREATE INDEX idx_question_lesson ON question(lesson_id, kind, seq);
    CREATE TABLE material_family(source_family TEXT PRIMARY KEY, lesson_id TEXT NOT NULL, knowledge_point_id TEXT NOT NULL);
    CREATE TABLE rubric(id TEXT PRIMARY KEY, question_id TEXT NOT NULL, version TEXT NOT NULL, payload_json TEXT NOT NULL);
    CREATE TABLE answer_variant(id TEXT PRIMARY KEY, question_id TEXT NOT NULL, text TEXT NOT NULL, note TEXT);
    CREATE TABLE media_resource(
        id TEXT PRIMARY KEY, kind TEXT NOT NULL, rel_path TEXT NOT NULL, voice TEXT, accent TEXT,
        duration_ms INTEGER NOT NULL, sha256 TEXT NOT NULL, bytes INTEGER NOT NULL, mime TEXT NOT NULL, text TEXT, sentence_id TEXT
    );
    CREATE TABLE id_mapping(from_id TEXT NOT NULL, to_id TEXT NOT NULL, kind TEXT NOT NULL, note TEXT, PRIMARY KEY(from_id, to_id, kind));
    CREATE TABLE grammar(id TEXT PRIMARY KEY, title TEXT NOT NULL, cn_explanation TEXT NOT NULL, lesson_id TEXT, examples_json TEXT);
    CREATE TABLE dialogue(id TEXT PRIMARY KEY, lesson_id TEXT, title TEXT NOT NULL, turns_json TEXT NOT NULL);
    CREATE TABLE article(id TEXT PRIMARY KEY, lesson_id TEXT, title TEXT NOT NULL, body_en TEXT NOT NULL, body_zh TEXT NOT NULL);
    CREATE TABLE phonetics(id TEXT PRIMARY KEY, symbol TEXT NOT NULL, example_word TEXT NOT NULL, example_zh TEXT, audio_media_id TEXT, group_name TEXT);
    CREATE TABLE word_list(id TEXT PRIMARY KEY, name TEXT NOT NULL, source TEXT, version TEXT);
    CREATE TABLE word_list_item(list_id TEXT NOT NULL, word_id TEXT NOT NULL, rank INTEGER NOT NULL, PRIMARY KEY(list_id, word_id));
    """

    public static func validate(_ content: PackContent, resourceType: String = PackFormat.resourceTypeCourse, availableMediaRelPaths: Set<String>? = nil) -> [String] {
        var issues: [String] = []
        if resourceType != PackFormat.resourceTypeCourse && resourceType != PackFormat.resourceTypeDictionary {
            issues.append("未识别的资源类型：\(resourceType)")
        }
        let courseIDs = Set(content.courses.map { $0.id })
        let lessonIDs = Set(content.lessons.map { $0.id })
        let kpIDs = Set(content.knowledgePoints.map { $0.id })
        let mediaIDs = Set(content.media.map { $0.id })
        let sentenceIDs = Set(content.sentences.map { $0.id })
        let wordIDs = Set(content.words.map { $0.id })
        let meaningIDs = Set(content.wordMeanings.map { $0.id })

        if wordIDs.count != content.words.count { issues.append("词条 ID 重复") }
        if meaningIDs.count != content.wordMeanings.count { issues.append("词义 ID 重复") }
        if resourceType == PackFormat.resourceTypeDictionary {
            if content.words.isEmpty { issues.append("词典包缺少词条") }
            if !content.courses.isEmpty || !content.lessons.isEmpty || !content.knowledgePoints.isEmpty || !content.questions.isEmpty || !content.answerVariants.isEmpty {
                issues.append("词典包不能混入课程、课时、知识点、题目或答案")
            }
            let meaningsByWord = Dictionary(grouping: content.wordMeanings, by: { $0.wordId })
            for word in content.words where (meaningsByWord[word.id] ?? []).isEmpty {
                issues.append("词条 \(word.id) 缺少有效义项")
            }
            for meaning in content.wordMeanings where meaning.cn.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                issues.append("词义 \(meaning.id) 缺少中文释义")
            }
            for sentence in content.sentences where sentence.lessonId != nil {
                issues.append("词典包句子 \(sentence.id) 不能引用课时")
            }
        }

        let questionIDs = Set(content.questions.map { $0.id })
        let sources = Set(content.sources.map { $0.id })
        let pointsByID = Dictionary(grouping: content.knowledgePoints, by: { $0.id })
        let meaningsByID = Dictionary(grouping: content.wordMeanings, by: { $0.id })
        let expected: [String: String] = [
            QuestionKind.listeningChoice.rawValue: Ability.listening.rawValue,
            QuestionKind.readingChoice.rawValue: Ability.reading.rawValue,
            QuestionKind.speakingResponse.rawValue: Ability.speaking.rawValue,
            QuestionKind.writingPrompt.rawValue: Ability.writing.rawValue
        ]
        for point in content.knowledgePoints where !lessonIDs.contains(point.lessonId) {
            issues.append("知识点 \(point.id) 缺少课时")
        }
        for v in content.answerVariants where !questionIDs.contains(v.questionId) {
            issues.append("答案 \(v.id) 缺少题目")
        }
        for word in content.words {
            if let id = word.audioId, !mediaIDs.contains(id) { issues.append("词条 \(word.id) 缺少音频") }
        }
        for ph in content.wordPhonetics {
            if !wordIDs.contains(ph.wordId) { issues.append("音标 \(ph.id) 缺少词条") }
            if let id = ph.audioId, !mediaIDs.contains(id) { issues.append("音标 \(ph.id) 缺少音频") }
        }
        for lesson in content.lessons {
            if !courseIDs.contains(lesson.courseId) { issues.append("课时 \(lesson.id) 引用了不存在的主题 \(lesson.courseId)") }
            for item in lesson.teaching {
                if let audioId = item.audioId, !mediaIDs.contains(audioId) { issues.append("课时 \(lesson.id) 的教学音频 \(audioId) 缺失") }
            }
        }
        for q in content.questions {
            if !lessonIDs.contains(q.lessonId) { issues.append("题目 \(q.id) 引用了不存在的课时 \(q.lessonId)") }
            if !kpIDs.contains(q.knowledgePointId) { issues.append("题目 \(q.id) 引用了不存在的知识点 \(q.knowledgePointId)") }
            if expected[q.kind] != q.ability {
                issues.append("题目 \(q.id) 的题型与能力不匹配")
            }
            if let point = pointsByID[q.knowledgePointId]?.first,
               point.lessonId != q.lessonId || point.ability != q.ability {
                issues.append("题目 \(q.id) 与知识点的课时或能力不一致")
            }
            if q.kind == QuestionKind.listeningChoice.rawValue {
                if q.payload.correctIndices?.count != 1 { issues.append("听力单选题 \(q.id) 需要唯一正确选项") }
                guard let audioId = q.payload.audioId, mediaIDs.contains(audioId) else {
                    issues.append("题目 \(q.id) 缺少听力音频"); continue
                }
                guard let options = q.payload.options, options.count >= 2 else { issues.append("题目 \(q.id) 选项不足"); continue }
                guard let correct = q.payload.correctIndices, !correct.isEmpty, correct.allSatisfy({ $0 >= 0 && $0 < options.count }) else {
                    issues.append("题目 \(q.id) 缺少正确选项"); continue
                }
            }
            if q.kind == QuestionKind.readingChoice.rawValue {
                guard let options = q.payload.options, options.count >= 2 else { issues.append("题目 \(q.id) 选项不足"); continue }
                guard let correct = q.payload.correctIndices, !correct.isEmpty, correct.allSatisfy({ $0 >= 0 && $0 < options.count }) else {
                    issues.append("题目 \(q.id) 缺少正确选项"); continue
                }
                if (q.payload.passageEn ?? "").isEmpty { issues.append("题目 \(q.id) 缺少阅读原文") }
            }
            if q.kind == QuestionKind.speakingResponse.rawValue || q.kind == QuestionKind.writingPrompt.rawValue {
                if let audioId = q.payload.audioId, !mediaIDs.contains(audioId) { issues.append("题目 \(q.id) 的提示音频 \(audioId) 缺失") }
                let points = q.payload.points ?? []
                if !points.contains(where: { $0.required && $0.trap != true }) {
                    issues.append("题目 \(q.id) 缺少必需评分信息点")
                }
                for rule in points {
                    if rule.anyOf.isEmpty || rule.anyOf.contains(where: {
                        $0.isEmpty || (try? NSRegularExpression(pattern: $0)) == nil
                    }) {
                        issues.append("题目 \(q.id) 的规则 \(rule.id) 无效")
                    }
                }
                if (q.payload.modelAnswer ?? "").isEmpty { issues.append("题目 \(q.id) 缺少参考答案") }
                if let wid = q.payload.boardLinkWord, !wordIDs.contains(wid) {
                    issues.append("题目 \(q.id) 的板书词条缺失")
                }
                for board in q.payload.board ?? [] {
                    if let wid = board.wordId, !wordIDs.contains(wid) { issues.append("板书词条 \(wid) 缺失") }
                    if let audioId = board.audioId, !mediaIDs.contains(audioId) { issues.append("题目 \(q.id) 的板书音频 \(audioId) 缺失") }
                }
            }
        }
        for media in content.media {
            if let paths = availableMediaRelPaths, !paths.contains(media.relPath) {
                issues.append("媒体文件缺失：\(media.relPath)")
            }
            if let sentenceId = media.sentenceId, !sentenceIDs.contains(sentenceId) {
                issues.append("媒体 \(media.id) 引用了不存在的句子 \(sentenceId)")
            }
        }
        for sentence in content.sentences {
            if let id = sentence.sourceId, !sources.contains(id) { issues.append("句子 \(sentence.id) 缺少来源 \(id)") }
            if let audioId = sentence.audioId, !mediaIDs.contains(audioId) { issues.append("句子 \(sentence.id) 的音频 \(audioId) 缺失") }
            if let lessonId = sentence.lessonId, !lessonIDs.contains(lessonId) { issues.append("句子 \(sentence.id) 引用了不存在的课时 \(lessonId)") }
        }
        for meaning in content.wordMeanings where !wordIDs.contains(meaning.wordId) {
            issues.append("词义 \(meaning.id) 引用了不存在的单词 \(meaning.wordId)")
        }
        for keyword in content.wordKeywords where !meaningIDs.contains(keyword.meaningId) {
            issues.append("中文关键词 \(keyword.keyword) 引用了不存在的词义 \(keyword.meaningId)")
        }
        for form in content.wordForms where !wordIDs.contains(form.wordId) {
            issues.append("词形 \(form.form) 引用了不存在的单词 \(form.wordId)")
        }
        for example in content.wordExamples {
            if let mid = example.meaningId, meaningsByID[mid]?.first?.wordId != example.wordId {
                issues.append("例句 \(example.id) 所指词义与词条不匹配")
            }
            if !wordIDs.contains(example.wordId) { issues.append("例句关联 \(example.id) 引用了不存在的单词") }
            if !sentenceIDs.contains(example.sentenceId) { issues.append("例句关联 \(example.id) 引用了不存在的句子 \(example.sentenceId)") }
        }
        for phrase in content.phrases {
            if let lessonId = phrase.lessonId, !lessonIDs.contains(lessonId) { issues.append("短语 \(phrase.id) 引用了不存在的课时 \(lessonId)") }
            if let wordId = phrase.wordId, !wordIDs.contains(wordId) { issues.append("短语 \(phrase.id) 引用了不存在的单词 \(wordId)") }
        }
        return issues
    }

    public static func build(content: PackContent, manifest: PackManifest, mediaFiles: [String: ManifestFile], into dbURL: URL, mediaRoot: URL) throws {
        let resourceType = manifest.resourceType ?? PackFormat.resourceTypeCourse
        let issues = validate(content, resourceType: resourceType, availableMediaRelPaths: Set(mediaFiles.keys))
        guard issues.isEmpty else { throw PackError.validationFailed(issues) }
        guard let contentFile = manifest.files.first(where: { $0.path == PackFormat.contentName }) else {
            throw PackError.invalidManifest("缺失内容清单")
        }

        try? FileManager.default.removeItem(at: dbURL)
        let queue = try DatabaseQueue(path: dbURL.path)
        var ftsAvailable = true
        try queue.write { db in
            try db.execute(sql: schema)
            try db.execute(sql: "INSERT INTO meta(key, value) VALUES ('format_version', ?), ('pack_id', ?), ('pack_version', ?)", arguments: [String(manifest.formatVersion), manifest.packId, manifest.packVersion])

            try db.execute(sql: "INSERT INTO resource_pack(pack_id, pack_version, format_version, min_client_version, title, summary, license, attribution, released_at, content_version_id, resource_type) VALUES (?,?,?,?,?,?,?,?,?,?,?)", arguments: [manifest.packId, manifest.packVersion, manifest.formatVersion, manifest.minClientVersion, manifest.title, manifest.summary, manifest.license, manifest.attribution, manifest.releasedAt, manifest.contentVersionId, resourceType])
            try db.execute(sql: "INSERT INTO content_version(id, pack_id, version, checksum, created_at) VALUES (?,?,?,?,?)", arguments: [manifest.contentVersionId, manifest.packId, manifest.packVersion, contentFile.sha256, ISO8601DateFormatter().string(from: Date())])

            for s in content.sources {
                try db.execute(sql: "INSERT INTO resource_source(id, title, organization, url, license, attribution, notes) VALUES (?,?,?,?,?,?,?)", arguments: [s.id, s.title, s.organization, s.url, s.license, s.attribution, s.notes])
            }
            for c in content.courses {
                try db.execute(sql: "INSERT INTO course(id, stage, seq, title, summary, installed, kind) VALUES (?,?,?,?,?,?,?)", arguments: [c.id, c.stage, c.seq, c.title, c.summary, c.installed ? 1 : 0, c.kind])
            }
            for l in content.lessons {
                try db.execute(sql: "INSERT INTO lesson(id, course_id, seq, title, goal, objective, minutes, kind, primary_ability, prereq_json, teaching_json, explanation, exam_tip, next_hint, installed) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)", arguments: [l.id, l.courseId, l.seq, l.title, l.goal, l.objective, l.minutes, l.kind, l.primaryAbility, JSONCoding.encodeString(l.prereq), JSONCoding.encodeString(l.teaching), l.explanation, l.examTip, l.nextHint, l.installed ? 1 : 0])
            }
            for k in content.knowledgePoints {
                try db.execute(sql: "INSERT INTO knowledge_point(id, lesson_id, ability, title, difficulty, kind, target_id) VALUES (?,?,?,?,?,?,?)", arguments: [k.id, k.lessonId, k.ability, k.title, k.difficulty, k.kind, k.targetId])
            }
            for w in content.words {
                try db.execute(sql: "INSERT INTO word(id, lemma, pos, ipa_us, ipa_uk, audio_media_id, freq_rank, review_status) VALUES (?,?,?,?,?,?,?,?)", arguments: [w.id, w.lemma, w.pos, w.ipaUs, w.ipaUk, w.audioId, w.freqRank, w.reviewStatus ?? "published"])
            }
            for m in content.wordMeanings {
                try db.execute(sql: "INSERT INTO word_meaning(id, word_id, pos, cn, en_gloss, sense_order, is_primary, review_status) VALUES (?,?,?,?,?,?,?,?)", arguments: [m.id, m.wordId, m.pos, m.cn, m.enGloss, m.senseOrder, m.isPrimary ? 1 : 0, m.reviewStatus ?? "published"])
            }
            for f in content.wordForms {
                try db.execute(sql: "INSERT INTO word_form(id, word_id, form, form_type) VALUES (?,?,?,?)", arguments: [f.id, f.wordId, f.form, f.formType])
            }
            for p in content.wordPhonetics {
                try db.execute(sql: "INSERT INTO word_phonetic(id, word_id, accent, ipa, audio_media_id) VALUES (?,?,?,?,?)", arguments: [p.id, p.wordId, p.accent, p.ipa, p.audioId])
            }
            for k in content.wordKeywords {
                try db.execute(sql: "INSERT OR IGNORE INTO word_keyword(keyword, meaning_id, weight) VALUES (?,?,?)", arguments: [k.keyword, k.meaningId, k.weight])
            }
            for p in content.phrases {
                try db.execute(sql: "INSERT INTO phrase(id, text, cn, lesson_id, word_id) VALUES (?,?,?,?,?)", arguments: [p.id, p.text, p.cn, p.lessonId, p.wordId])
            }
            for s in content.sentences {
                try db.execute(sql: "INSERT INTO sentence(id, text, zh, lesson_id, role, audio_media_id, source_id) VALUES (?,?,?,?,?,?,?)", arguments: [s.id, s.text, s.zh, s.lessonId, s.role, s.audioId, s.sourceId])
            }
            for e in content.wordExamples {
                try db.execute(sql: "INSERT INTO word_example(id, word_id, sentence_id, meaning_id, lesson_id) VALUES (?,?,?,?,?)", arguments: [e.id, e.wordId, e.sentenceId, e.meaningId, e.lessonId])
            }
            for q in content.questions {
                try db.execute(sql: "INSERT INTO question(id, lesson_id, knowledge_point_id, ability, kind, difficulty, seq, source_family, variant_role, status, stem, payload_json, rubric_version) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)", arguments: [q.id, q.lessonId, q.knowledgePointId, q.ability, q.kind, q.difficulty, q.seq, q.sourceFamily, q.variantRole, q.status, q.stem, JSONCoding.encodeString(q.payload), q.rubricVersion])
                try db.execute(sql: "INSERT OR IGNORE INTO material_family(source_family, lesson_id, knowledge_point_id) VALUES (?,?,?)", arguments: [q.sourceFamily, q.lessonId, q.knowledgePointId])
                try db.execute(sql: "INSERT OR REPLACE INTO rubric(id, question_id, version, payload_json) VALUES (?,?,?,?)", arguments: ["rubric.\(q.id).\(q.rubricVersion)", q.id, q.rubricVersion, JSONCoding.encodeString(q.payload)])
            }
            for a in content.answerVariants {
                try db.execute(sql: "INSERT INTO answer_variant(id, question_id, text, note) VALUES (?,?,?,?)", arguments: [a.id, a.questionId, a.text, a.note])
            }
            for m in content.media {
                guard let file = mediaFiles[m.relPath] else { throw PackError.missingFile(m.relPath) }
                try db.execute(sql: "INSERT INTO media_resource(id, kind, rel_path, voice, accent, duration_ms, sha256, bytes, mime, text, sentence_id) VALUES (?,?,?,?,?,?,?,?,?,?,?)", arguments: [m.id, m.kind, m.relPath, m.voice, m.accent, m.durationMs, file.sha256, file.bytes, m.mime, m.text, m.sentenceId])
            }
            let listID = "list.\(manifest.packId.lowercased()).core"
            let listName = resourceType == PackFormat.resourceTypeDictionary ? manifest.title : "\(manifest.packId) 核心词"
            try db.execute(sql: "INSERT INTO word_list(id, name, source, version) VALUES (?,?,?,?)", arguments: [listID, listName, manifest.attribution, manifest.packVersion])
            for (index, w) in content.words.enumerated() {
                try db.execute(sql: "INSERT INTO word_list_item(list_id, word_id, rank) VALUES (?, ?, ?)", arguments: [listID, w.id, index + 1])
            }
            for mapping in content.idMappings ?? [] {
                try db.execute(sql: "INSERT OR IGNORE INTO id_mapping(from_id, to_id, kind, note) VALUES (?,?,?,?)", arguments: [mapping.fromId, mapping.toId, mapping.kind, mapping.note])
            }
            do {
                try db.execute(sql: "CREATE VIRTUAL TABLE temp.fts_probe USING fts5(x)")
                try db.execute(sql: "DROP TABLE temp.fts_probe")
            } catch {
                ftsAvailable = false
            }
            if ftsAvailable {
                try db.execute(sql: "CREATE VIRTUAL TABLE sentence_fts USING fts5(text, zh)")
                try db.execute(sql: "INSERT INTO sentence_fts(rowid, text, zh) SELECT rowid, text, zh FROM sentence WHERE role IN ('teaching','example') AND id NOT GLOB 's.ex.model*'")
            }
            try db.execute(sql: "INSERT OR REPLACE INTO meta(key, value) VALUES ('fts5', ?)", arguments: [ftsAvailable ? "on" : "off"])
        }
    }
}
