extends RefCounted

const VAR := "XIAOKE_KS_IN"
const MARK := "; ↓ 已经加密收好了（在 brain_keys.cfg 里），这里留空就行；要换 key 就重新填进引号里、再点「重新读设定」"
const SCRIPT := """$ProgressPreference='SilentlyContinue'
Add-Type -AssemblyName System.Security
$s=[Text.Encoding]::UTF8.GetBytes('xiaoke-pet-keystore')
$u=[Security.Cryptography.DataProtectionScope]::CurrentUser
foreach($l in ($env:XIAOKE_KS_IN -split ' ')){
 try{
  $b=[Convert]::FromBase64String($l.Substring(1))
  if($l.Substring(0,1) -eq 'E'){
   $e=[Security.Cryptography.ProtectedData]::Protect($b,$s,$u)
   $c=[Security.Cryptography.ProtectedData]::Unprotect($e,$s,$u)
   if([Convert]::ToBase64String($c) -ne [Convert]::ToBase64String($b)){throw 'x'}
   'OK'+[Convert]::ToBase64String($e)
  }else{
   'OK'+[Convert]::ToBase64String([Security.Cryptography.ProtectedData]::Unprotect($b,$s,$u))
  }
 }catch{'NO'}
}
"""


static func available() -> bool:
	return OS.get_name() == "Windows"


static func crypt(jobs: Array) -> Array:
	var res: Array = []
	res.resize(jobs.size())
	res.fill("")
	if jobs.is_empty() or not available():
		return res
	var parts := PackedStringArray()
	for j in jobs:
		parts.append(("E" + Marshalls.utf8_to_base64(String(j[1]))) if String(j[0]) == "E" else ("D" + String(j[1])))
	var exe := OS.get_environment("SystemRoot").path_join("System32/WindowsPowerShell/v1.0/powershell.exe")
	var out: Array = []
	OS.set_environment(VAR, " ".join(parts))
	var code := OS.execute(exe, ["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-EncodedCommand",
		Marshalls.raw_to_base64(SCRIPT.to_utf16_buffer())], out)
	OS.unset_environment(VAR)
	if code != 0 or out.is_empty():
		return res
	var lines: Array = []
	for l in String(out[0]).split("\n"):
		var t := l.strip_edges()
		if t.begins_with("OK") or t == "NO":
			lines.append(t)
	if lines.size() != jobs.size():
		return res
	for i in jobs.size():
		var t := String(lines[i])
		if t.begins_with("OK"):
			res[i] = t.substr(2) if String(jobs[i][0]) == "E" else Marshalls.base64_to_utf8(t.substr(2))
	return res


static func settle(cfg: String, store: String, sections: Array) -> Dictionary:
	var keys := {}
	var notes: Array = []
	var cf := ConfigFile.new()
	var ok := cf.load(cfg) == OK
	for p in sections:
		keys[p] = String(cf.get_value(p, "key", "")).strip_edges() if ok else ""
	if not available():
		return {"keys": keys, "notes": notes}
	var st := ConfigFile.new()
	st.load(store)
	var jobs: Array = []
	var who: Array = []
	for p in sections:
		if keys[p] != "":
			jobs.append(["E", keys[p]])
			who.append(p)
		elif String(st.get_value(p, "key", "")) != "":
			jobs.append(["D", String(st.get_value(p, "key", ""))])
			who.append(p)
	if jobs.is_empty():
		return {"keys": keys, "notes": notes}
	var res := crypt(jobs)
	var fresh: Array = []
	for i in jobs.size():
		var p: String = who[i]
		if String(jobs[i][0]) == "E":
			if String(res[i]) == "":
				notes.append("%s 的 key 没加密成，先照明文用着（还留在 brain.cfg 里）" % p)
			else:
				st.set_value(p, "key", String(res[i]))
				fresh.append(p)
		else:
			keys[p] = String(res[i])
			if keys[p] == "":
				notes.append("%s 存着的 key 解不开（换过 Windows 账户或者换了机器？），要在 brain.cfg 里重新填一次" % p)
	if not fresh.is_empty():
		if st.save(store) != OK:
			notes.append("密文存不进 %s，key 先照明文用着" % store)
		elif _blank(cfg, fresh):
			notes.append("key 已经加密收好、brain.cfg 里的明文清掉了：%s" % "、".join(fresh))
		else:
			notes.append("key 加密存好了，可 brain.cfg 里的明文没清掉（文件正被占着？）：%s；下次读设定再试" % "、".join(fresh))
	return {"keys": keys, "notes": notes}


static func forget(store: String) -> void:
	if FileAccess.file_exists(store):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(store))


static func stored(store: String, sections: Array) -> Array:
	var st := ConfigFile.new()
	st.load(store)
	return sections.filter(func(p): return String(st.get_value(p, "key", "")) != "")


static func _blank(cfg: String, sections: Array) -> bool:
	var text := FileAccess.get_file_as_string(cfg)
	if text == "":
		return false
	var lines := text.split("\n")
	var sec := ""
	var out := PackedStringArray()
	for line in lines:
		var cr := "\r" if line.ends_with("\r") else ""
		var t := line.strip_edges()
		if t.begins_with("[") and t.ends_with("]"):
			sec = t.substr(1, t.length() - 2).strip_edges()
		elif sec in sections and t.begins_with("key") and t.substr(3).strip_edges().begins_with("="):
			if out.is_empty() or out[out.size() - 1].strip_edges() != MARK:
				out.append(MARK + cr)
			out.append("key=\"\"" + cr)
			continue
		out.append(line)
	var f := FileAccess.open(cfg, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string("\n".join(out))
	f.close()
	var cf := ConfigFile.new()
	if cf.load(cfg) != OK:
		return false
	for p in sections:
		if String(cf.get_value(p, "key", "")).strip_edges() != "":
			return false
	return true
