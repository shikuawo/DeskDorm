extends RefCounted

const EVERY := 5
const SCRIPT := """$ProgressPreference='SilentlyContinue'
$owner=%d
Add-Type -Namespace XK -Name Idle -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
[DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LASTINPUTINFO p);
public static uint Ms() { LASTINPUTINFO i = new LASTINPUTINFO(); i.cbSize = (uint)Marshal.SizeOf(i); if (!GetLastInputInfo(ref i)) return 0xFFFFFFFF; return ((uint)Environment.TickCount) - i.dwTime; }
'@
while($true){
 if(-not (Get-Process -Id $owner -ErrorAction SilentlyContinue)){ break }
 try{ [Console]::Out.WriteLine([XK.Idle]::Ms()); [Console]::Out.Flush() }catch{ break }
 Start-Sleep -Seconds %d
}
"""

var pid := -1
var _pipe: FileAccess
var _thread: Thread
var _mutex := Mutex.new()
var _stop := false
var _idle := -1.0
var _fresh := false


func start() -> bool:
	if OS.get_name() != "Windows" or pid > 0:
		return false
	var exe := OS.get_environment("SystemRoot").path_join("System32/WindowsPowerShell/v1.0/powershell.exe")
	var r := OS.execute_with_pipe(exe, ["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-EncodedCommand",
		Marshalls.raw_to_base64((SCRIPT % [OS.get_process_id(), EVERY]).to_utf16_buffer())])
	if r.is_empty() or not r.has("stdio"):
		return false
	pid = int(r["pid"])
	_pipe = r["stdio"]
	_thread = Thread.new()
	_thread.start(_read)
	return true


func _read() -> void:
	while not _stop:
		var line := _pipe.get_line().strip_edges()
		if line == "":
			if not OS.is_process_running(pid):
				break
			OS.delay_msec(200)
			continue
		if line.is_valid_int() and int(line) >= 0 and int(line) < 4000000000:
			_mutex.lock()
			_idle = float(line) / 1000.0
			_fresh = true
			_mutex.unlock()


func take() -> float:
	_mutex.lock()
	var v := _idle if _fresh else -1.0
	_fresh = false
	_mutex.unlock()
	return v


func stop() -> void:
	_stop = true
	if pid > 0:
		OS.kill(pid)
		pid = -1
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null
	_pipe = null
