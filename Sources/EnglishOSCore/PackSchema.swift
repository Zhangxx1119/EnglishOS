import Foundation

public struct PackManifest: Codable, Equatable, Sendable {
    public var packId: String
    public var packVersion: String
    public var formatVersion: Int
    public var minClientVersion: String
    public var title: String
    public var summary: String
    public var license: String
    public var attribution: String
    public var releasedAt: String
    public var requiredPacks: [String]
    public var contentVersionId: String
    public var files: [ManifestFile]
    public var resourceType: String?

    public init(packId: String, packVersion: String, formatVersion: Int = 1, minClientVersion: String = "1.0.0", title: String, summary: String, license: String, attribution: String, releasedAt: String, requiredPacks: [String] = [], contentVersionId: String, files: [ManifestFile], resourceType: String? = nil) {
        self.packId = packId
        self.packVersion = packVersion
        self.formatVersion = formatVersion
        self.minClientVersion = minClientVersion
        self.title = title
        self.summary = summary
        self.license = license
        self.attribution = attribution
        self.releasedAt = releasedAt
        self.requiredPacks = requiredPacks
        self.contentVersionId = contentVersionId
        self.files = files
        self.resourceType = resourceType
    }
}

public struct IdMappingRecord: Codable, Equatable, Sendable {
    public var fromId: String
    public var toId: String
    public var kind: String
    public var note: String?

    public init(fromId: String, toId: String, kind: String, note: String? = nil) {
        self.fromId = fromId; self.toId = toId; self.kind = kind; self.note = note
    }
}

public struct ManifestFile: Codable, Equatable, Sendable {
    public var path: String
    public var sha256: String
    public var bytes: Int
    public var kind: String

    public init(path: String, sha256: String, bytes: Int, kind: String) {
        self.path = path
        self.sha256 = sha256
        self.bytes = bytes
        self.kind = kind
    }
}

public struct PackContent: Codable, Sendable {
    public var catalogVersion: String
    public var courses: [CourseRecord]
    public var lessons: [LessonRecord]
    public var knowledgePoints: [KnowledgePointRecord]
    public var words: [WordRecord]
    public var wordMeanings: [WordMeaningRecord]
    public var wordForms: [WordFormRecord]
    public var wordPhonetics: [WordPhoneticRecord]
    public var wordKeywords: [WordKeywordRecord]
    public var phrases: [PhraseRecord]
    public var sentences: [SentenceRecord]
    public var wordExamples: [WordExampleRecord]
    public var questions: [QuestionRecord]
    public var media: [MediaRecord]
    public var sources: [SourceRecord]
    public var answerVariants: [AnswerVariantRecord]
    public var idMappings: [IdMappingRecord]?
    public var week1: Week1ContentRecord?

    public init(catalogVersion: String, courses: [CourseRecord], lessons: [LessonRecord], knowledgePoints: [KnowledgePointRecord], words: [WordRecord], wordMeanings: [WordMeaningRecord], wordForms: [WordFormRecord], wordPhonetics: [WordPhoneticRecord], wordKeywords: [WordKeywordRecord], phrases: [PhraseRecord], sentences: [SentenceRecord], wordExamples: [WordExampleRecord] = [], questions: [QuestionRecord], media: [MediaRecord], sources: [SourceRecord], answerVariants: [AnswerVariantRecord], idMappings: [IdMappingRecord]? = nil, week1: Week1ContentRecord? = nil) {
        self.catalogVersion = catalogVersion
        self.courses = courses
        self.lessons = lessons
        self.knowledgePoints = knowledgePoints
        self.words = words
        self.wordMeanings = wordMeanings
        self.wordForms = wordForms
        self.wordPhonetics = wordPhonetics
        self.wordKeywords = wordKeywords
        self.phrases = phrases
        self.sentences = sentences
        self.wordExamples = wordExamples
        self.questions = questions
        self.media = media
        self.sources = sources
        self.answerVariants = answerVariants
        self.idMappings = idMappings
        self.week1 = week1
    }
}

public struct Week1ContentRecord: Codable, Equatable, Sendable {
    public var lessons: [Week1LessonRecord]
    public var dialogues: [Week1DialogueRecord]?
    public var cards: [Week1CardRecord]
    public var listening: [Week1ListeningRecord]
    public var transfers: [Week1TransferRecord]

    public init(lessons: [Week1LessonRecord], dialogues: [Week1DialogueRecord]? = nil, cards: [Week1CardRecord], listening: [Week1ListeningRecord], transfers: [Week1TransferRecord]) {
        self.lessons = lessons; self.dialogues = dialogues; self.cards = cards; self.listening = listening; self.transfers = transfers
    }
}

public struct Week1LessonRecord: Codable, Equatable, Sendable {
    public var day: Int
    public var goal: String
    public var focus: [String]
    public var frames: [String]
    public var cue: String
    public var swap: String
    public var exit: String
    public init(day: Int, goal: String, focus: [String], frames: [String], cue: String, swap: String, exit: String) {
        self.day = day; self.goal = goal; self.focus = focus; self.frames = frames; self.cue = cue; self.swap = swap; self.exit = exit
    }
}

public struct Week1DialogueRecord: Codable, Equatable, Sendable {
    public var day: Int
    public var line: Int
    public var speaker: String
    public var en: String
    public var zh: String
    public var audioId: String?
    public init(day: Int, line: Int, speaker: String, en: String, zh: String, audioId: String? = nil) {
        self.day = day; self.line = line; self.speaker = speaker; self.en = en; self.zh = zh; self.audioId = audioId
    }
}

public struct Week1FormRecord: Codable, Equatable, Sendable {
    public var kind: String
    public var form: String
    public init(kind: String, form: String) { self.kind = kind; self.form = form }
}

public struct Week1CardRecord: Codable, Equatable, Sendable {
    public var candidateId: String
    public var meaningId: String
    public var wordId: String
    public var lemma: String
    public var day: Int
    public var pos: String
    public var ipaUs: String
    public var forms: [Week1FormRecord]
    public var phrase: String
    public var phraseZh: String
    public var promptZh: String
    public var model: String
    public var enGloss: String
    public var example: String
    public var translation: String
    public var exampleSentenceId: String?
    public var exampleAudioId: String?
    public init(candidateId: String, meaningId: String, wordId: String, lemma: String, day: Int, pos: String, ipaUs: String, forms: [Week1FormRecord], phrase: String, phraseZh: String, promptZh: String, model: String, enGloss: String, example: String, translation: String, exampleSentenceId: String? = nil, exampleAudioId: String? = nil) {
        self.candidateId = candidateId; self.meaningId = meaningId; self.wordId = wordId; self.lemma = lemma; self.day = day; self.pos = pos; self.ipaUs = ipaUs; self.forms = forms; self.phrase = phrase; self.phraseZh = phraseZh; self.promptZh = promptZh; self.model = model; self.enGloss = enGloss; self.example = example; self.translation = translation; self.exampleSentenceId = exampleSentenceId; self.exampleAudioId = exampleAudioId
    }
}

public struct Week1ListeningRecord: Codable, Equatable, Sendable {
    public var family: String
    public var meaningId: String
    public var script: String
    public var correctZh: String
    public var distractorZh: String
    public var audioId: String
    public init(family: String, meaningId: String, script: String, correctZh: String, distractorZh: String, audioId: String) {
        self.family = family; self.meaningId = meaningId; self.script = script; self.correctZh = correctZh; self.distractorZh = distractorZh; self.audioId = audioId
    }
}

public struct Week1TransferRecord: Codable, Equatable, Sendable {
    public var family: String
    public var fromDay: Int
    public var script: String
    public var prompt: String
    public var must: [String]
    public var oral: [String]
    public var message: String
    public var reject: String
    public var why: String
    public var audioId: String
    public init(family: String, fromDay: Int, script: String, prompt: String, must: [String], oral: [String], message: String, reject: String, why: String, audioId: String) {
        self.family = family; self.fromDay = fromDay; self.script = script; self.prompt = prompt; self.must = must; self.oral = oral; self.message = message; self.reject = reject; self.why = why; self.audioId = audioId
    }
}

public struct WordExampleRecord: Codable, Equatable, Sendable {
    public var id: String
    public var wordId: String
    public var sentenceId: String
    public var meaningId: String?
    public var lessonId: String?

    public init(id: String, wordId: String, sentenceId: String, meaningId: String? = nil, lessonId: String? = nil) {
        self.id = id; self.wordId = wordId; self.sentenceId = sentenceId; self.meaningId = meaningId; self.lessonId = lessonId
    }
}

public struct CourseRecord: Codable, Equatable, Sendable {
    public var id: String
    public var stage: String
    public var seq: Int
    public var title: String
    public var summary: String
    public var installed: Bool
    public var kind: String

    public init(id: String, stage: String, seq: Int, title: String, summary: String, installed: Bool, kind: String) {
        self.id = id; self.stage = stage; self.seq = seq; self.title = title; self.summary = summary; self.installed = installed; self.kind = kind
    }
}

public struct TeachingItemRecord: Codable, Equatable, Sendable {
    public var id: String
    public var en: String
    public var zh: String
    public var note: String?
    public var audioId: String?
    public var voice: String?

    public init(id: String, en: String, zh: String, note: String? = nil, audioId: String? = nil, voice: String? = nil) {
        self.id = id; self.en = en; self.zh = zh; self.note = note; self.audioId = audioId; self.voice = voice
    }
}

public struct LessonRecord: Codable, Equatable, Sendable {
    public var id: String
    public var courseId: String
    public var seq: Int
    public var title: String
    public var goal: String
    public var objective: String
    public var minutes: Int
    public var kind: String
    public var primaryAbility: String
    public var prereq: [String]
    public var teaching: [TeachingItemRecord]
    public var explanation: String
    public var examTip: String
    public var nextHint: String
    public var installed: Bool

    public init(id: String, courseId: String, seq: Int, title: String, goal: String, objective: String, minutes: Int, kind: String, primaryAbility: String, prereq: [String] = [], teaching: [TeachingItemRecord] = [], explanation: String = "", examTip: String = "", nextHint: String = "", installed: Bool = true) {
        self.id = id; self.courseId = courseId; self.seq = seq; self.title = title; self.goal = goal; self.objective = objective; self.minutes = minutes; self.kind = kind; self.primaryAbility = primaryAbility; self.prereq = prereq; self.teaching = teaching; self.explanation = explanation; self.examTip = examTip; self.nextHint = nextHint; self.installed = installed
    }
}

public struct KnowledgePointRecord: Codable, Equatable, Sendable {
    public var id: String
    public var lessonId: String
    public var ability: String
    public var title: String
    public var difficulty: String
    public var kind: String
    public var targetId: String?

    public init(id: String, lessonId: String, ability: String, title: String, difficulty: String = "basic", kind: String = "intent", targetId: String? = nil) {
        self.id = id; self.lessonId = lessonId; self.ability = ability; self.title = title; self.difficulty = difficulty; self.kind = kind; self.targetId = targetId
    }
}

public struct WordRecord: Codable, Equatable, Sendable {
    public var id: String
    public var lemma: String
    public var pos: String
    public var ipaUs: String
    public var ipaUk: String?
    public var audioId: String?
    public var freqRank: Int?
    public var reviewStatus: String?

    public init(id: String, lemma: String, pos: String, ipaUs: String, ipaUk: String? = nil, audioId: String? = nil, freqRank: Int? = nil, reviewStatus: String? = nil) {
        self.id = id; self.lemma = lemma; self.pos = pos; self.ipaUs = ipaUs; self.ipaUk = ipaUk; self.audioId = audioId; self.freqRank = freqRank; self.reviewStatus = reviewStatus
    }
}

public struct WordMeaningRecord: Codable, Equatable, Sendable {
    public var id: String
    public var wordId: String
    public var pos: String
    public var cn: String
    public var enGloss: String
    public var senseOrder: Int
    public var isPrimary: Bool
    public var reviewStatus: String?

    public init(id: String, wordId: String, pos: String, cn: String, enGloss: String, senseOrder: Int = 1, isPrimary: Bool = true, reviewStatus: String? = nil) {
        self.id = id; self.wordId = wordId; self.pos = pos; self.cn = cn; self.enGloss = enGloss; self.senseOrder = senseOrder; self.isPrimary = isPrimary; self.reviewStatus = reviewStatus
    }
}

public struct WordFormRecord: Codable, Equatable, Sendable {
    public var id: String
    public var wordId: String
    public var form: String
    public var formType: String

    public init(id: String, wordId: String, form: String, formType: String) {
        self.id = id; self.wordId = wordId; self.form = form; self.formType = formType
    }
}

public struct WordPhoneticRecord: Codable, Equatable, Sendable {
    public var id: String
    public var wordId: String
    public var accent: String
    public var ipa: String
    public var audioId: String?

    public init(id: String, wordId: String, accent: String, ipa: String, audioId: String? = nil) {
        self.id = id; self.wordId = wordId; self.accent = accent; self.ipa = ipa; self.audioId = audioId
    }
}

public struct WordKeywordRecord: Codable, Equatable, Sendable {
    public var keyword: String
    public var meaningId: String
    public var weight: Int

    public init(keyword: String, meaningId: String, weight: Int = 1) {
        self.keyword = keyword; self.meaningId = meaningId; self.weight = weight
    }
}

public struct PhraseRecord: Codable, Equatable, Sendable {
    public var id: String
    public var text: String
    public var cn: String
    public var lessonId: String?
    public var wordId: String?

    public init(id: String, text: String, cn: String, lessonId: String? = nil, wordId: String? = nil) {
        self.id = id; self.text = text; self.cn = cn; self.lessonId = lessonId; self.wordId = wordId
    }
}

public struct SentenceRecord: Codable, Equatable, Sendable {
    public var id: String
    public var text: String
    public var zh: String
    public var lessonId: String?
    public var role: String
    public var audioId: String?
    public var sourceId: String?

    public init(id: String, text: String, zh: String, lessonId: String? = nil, role: String = "example", audioId: String? = nil, sourceId: String? = nil) {
        self.id = id; self.text = text; self.zh = zh; self.lessonId = lessonId; self.role = role; self.audioId = audioId; self.sourceId = sourceId
    }
}

public struct QuestionRecord: Codable, Equatable, Sendable {
    public var id: String
    public var lessonId: String
    public var knowledgePointId: String
    public var ability: String
    public var kind: String
    public var difficulty: String
    public var seq: Int
    public var sourceFamily: String
    public var variantRole: String
    public var status: String
    public var stem: String
    public var payload: QuestionPayload
    public var rubricVersion: String

    public init(id: String, lessonId: String, knowledgePointId: String, ability: String, kind: String, difficulty: String = "basic", seq: Int = 1, sourceFamily: String, variantRole: String = "check", status: String = "published", stem: String = "", payload: QuestionPayload, rubricVersion: String = "r1") {
        self.id = id; self.lessonId = lessonId; self.knowledgePointId = knowledgePointId; self.ability = ability; self.kind = kind; self.difficulty = difficulty; self.seq = seq; self.sourceFamily = sourceFamily; self.variantRole = variantRole; self.status = status; self.stem = stem; self.payload = payload; self.rubricVersion = rubricVersion
    }
}

public struct QuestionOption: Codable, Equatable, Sendable {
    public var text: String
    public init(text: String) { self.text = text }
}

public struct BoardExpression: Codable, Equatable, Sendable {
    public var en: String
    public var zh: String
    public var audioId: String?
    public var wordId: String?

    public init(en: String, zh: String, audioId: String? = nil, wordId: String? = nil) {
        self.en = en; self.zh = zh; self.audioId = audioId; self.wordId = wordId
    }
}

public struct InfoPointRule: Codable, Equatable, Sendable {
    public var id: String
    public var label: String
    public var required: Bool
    public var anyOf: [String]
    public var kind: String?
    public var hintZh: String?
    public var trap: Bool?
    public var evidenceHint: String?

    public init(id: String, label: String, required: Bool = true, anyOf: [String], kind: String? = nil, hintZh: String? = nil, trap: Bool? = nil, evidenceHint: String? = nil) {
        self.id = id; self.label = label; self.required = required; self.anyOf = anyOf; self.kind = kind; self.hintZh = hintZh; self.trap = trap; self.evidenceHint = evidenceHint
    }
}

public struct QuestionPayload: Codable, Equatable, Sendable {
    public var promptZh: String?
    public var audioId: String?
    public var audioText: String?
    public var audioZh: String?
    public var voice: String?
    public var options: [QuestionOption]?
    public var correctIndices: [Int]?
    public var optionFeedback: [String]?
    public var points: [InfoPointRule]?
    public var modelAnswer: String?
    public var acceptedAnswers: [String]?
    public var hints: [String]?
    public var explanationZh: String?
    public var passageEn: String?
    public var passageZh: String?
    public var taskZh: String?
    public var sentenceStart: String?
    public var board: [BoardExpression]?
    public var boardLinkWord: String?
    public var feedbackTitleZh: String?
    public var feedbackNoteZh: String?
    public var feedbackDetailZh: String?
    public var successZh: String?
    public var readingPointLabels: [String]?

    public init(promptZh: String? = nil, audioId: String? = nil, audioText: String? = nil, audioZh: String? = nil, voice: String? = nil, options: [QuestionOption]? = nil, correctIndices: [Int]? = nil, optionFeedback: [String]? = nil, points: [InfoPointRule]? = nil, modelAnswer: String? = nil, acceptedAnswers: [String]? = nil, hints: [String]? = nil, explanationZh: String? = nil, passageEn: String? = nil, passageZh: String? = nil, taskZh: String? = nil, sentenceStart: String? = nil, board: [BoardExpression]? = nil, boardLinkWord: String? = nil, feedbackTitleZh: String? = nil, feedbackNoteZh: String? = nil, feedbackDetailZh: String? = nil, successZh: String? = nil, readingPointLabels: [String]? = nil) {
        self.promptZh = promptZh; self.audioId = audioId; self.audioText = audioText; self.audioZh = audioZh; self.voice = voice; self.options = options; self.correctIndices = correctIndices; self.optionFeedback = optionFeedback; self.points = points; self.modelAnswer = modelAnswer; self.acceptedAnswers = acceptedAnswers; self.hints = hints; self.explanationZh = explanationZh; self.passageEn = passageEn; self.passageZh = passageZh; self.taskZh = taskZh; self.sentenceStart = sentenceStart; self.board = board; self.boardLinkWord = boardLinkWord; self.feedbackTitleZh = feedbackTitleZh; self.feedbackNoteZh = feedbackNoteZh; self.feedbackDetailZh = feedbackDetailZh; self.successZh = successZh; self.readingPointLabels = readingPointLabels
    }
}

public struct MediaRecord: Codable, Equatable, Sendable {
    public var id: String
    public var kind: String
    public var relPath: String
    public var voice: String?
    public var accent: String?
    public var durationMs: Int
    public var mime: String
    public var text: String?
    public var sentenceId: String?
    public var purpose: String?
    public var sourceId: String?

    public init(id: String, kind: String, relPath: String, voice: String? = nil, accent: String? = nil, durationMs: Int, mime: String = "audio/aiff", text: String? = nil, sentenceId: String? = nil, purpose: String? = nil, sourceId: String? = nil) {
        self.id = id; self.kind = kind; self.relPath = relPath; self.voice = voice; self.accent = accent; self.durationMs = durationMs; self.mime = mime; self.text = text; self.sentenceId = sentenceId; self.purpose = purpose; self.sourceId = sourceId
    }
}

public struct SourceRecord: Codable, Equatable, Sendable {
    public var id: String
    public var title: String
    public var organization: String
    public var url: String
    public var license: String
    public var attribution: String
    public var notes: String

    public init(id: String, title: String, organization: String, url: String = "", license: String, attribution: String, notes: String = "") {
        self.id = id; self.title = title; self.organization = organization; self.url = url; self.license = license; self.attribution = attribution; self.notes = notes
    }
}

public struct AnswerVariantRecord: Codable, Equatable, Sendable {
    public var id: String
    public var questionId: String
    public var text: String
    public var note: String

    public init(id: String, questionId: String, text: String, note: String = "") {
        self.id = id; self.questionId = questionId; self.text = text; self.note = note
    }
}
