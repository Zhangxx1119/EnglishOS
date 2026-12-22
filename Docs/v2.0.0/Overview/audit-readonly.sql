-- Content DB snapshot only. Verify these columns against the installed build first.
PRAGMA query_only = ON;
PRAGMA quick_check;
SELECT COUNT(*) AS words, COUNT(DISTINCT lower(trim(lemma))) AS normalized,
 SUM(CASE WHEN trim(coalesce(ipa_us,''))='' THEN 1 ELSE 0 END) AS missing_ipa,
 SUM(CASE WHEN trim(coalesce(pos,''))='' THEN 1 ELSE 0 END) AS missing_pos FROM word;
SELECT COUNT(*) AS senses, COUNT(DISTINCT word_id) AS covered,
 SUM(CASE WHEN trim(coalesce(cn,''))='' THEN 1 ELSE 0 END) AS missing_cn FROM word_meaning;
SELECT COUNT(*) AS orphan_senses FROM word_meaning m LEFT JOIN word w ON m.word_id=w.id WHERE w.id IS NULL;
SELECT COUNT(*) AS missing_media FROM word w LEFT JOIN media_resource m ON w.audio_media_id=m.id
 WHERE m.id IS NULL OR m.duration_ms<=0 OR m.bytes<=0 OR trim(m.rel_path)='';
SELECT COUNT(*) AS forms FROM word_form;
SELECT word_id, id, pos FROM word_meaning WHERE id IN ('m.update.2','m.work.2','m.confirm.1') ORDER BY id;
