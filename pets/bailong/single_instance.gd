extends Node

signal knocked(msg: String)

var answer: Callable
var _asks: Array = []

const BASE_PORT := 47600
const PORT_SPAN := 300
const WAIT_MS := 1500

var pet_id := ""
var port := 0
var _server: TCPServer = null
var _peers: Array = []


static func port_for(id: String) -> int:
	return BASE_PORT + absi(id.hash()) % PORT_SPAN


func claim(id: String, msg := "hello") -> bool:
	pet_id = id
	port = port_for(id)
	_server = TCPServer.new()
	if _server.listen(port, "127.0.0.1") == OK:
		return true
	_server = null
	var r := knock(id, msg)
	if r == "same":
		return false
	push_warning("单开锁：端口 %d 被别的程序占着（%s），这次不管单开，照常启动" % [port, r])
	return true


static func knock(id: String, msg := "hello") -> String:
	var c := StreamPeerTCP.new()
	if c.connect_to_host("127.0.0.1", port_for(id)) != OK:
		return "none"
	var t0 := Time.get_ticks_msec()
	var sent := false
	var got := ""
	while Time.get_ticks_msec() - t0 < WAIT_MS:
		c.poll()
		var st := c.get_status()
		if st == StreamPeerTCP.STATUS_ERROR or st == StreamPeerTCP.STATUS_NONE:
			return "none"
		if st == StreamPeerTCP.STATUS_CONNECTED:
			if not sent:
				c.put_data(("PET?%s %s\n" % [id, msg]).to_utf8_buffer())
				sent = true
			var n := c.get_available_bytes()
			if n > 0:
				got += c.get_utf8_string(n)
				if got.contains("\n"):
					c.disconnect_from_host()
					return "same" if got.strip_edges() == "PET!" + id else "other"
		OS.delay_msec(10)
	c.disconnect_from_host()
	return "other" if sent else "none"


func ask(id: String, q: Dictionary, cb: Callable, ms := 2500) -> void:
	var c := StreamPeerTCP.new()
	if c.connect_to_host("127.0.0.1", port_for(id)) != OK:
		cb.call_deferred(null)
		return
	_asks.append([c, Time.get_ticks_msec(), false, PackedByteArray(), id, JSON.stringify(q), cb, ms])


func _poll_asks() -> void:
	for a in _asks.duplicate():
		var c: StreamPeerTCP = a[0]
		c.poll()
		var st := c.get_status()
		var buf: PackedByteArray = a[3]
		var done := false
		if st == StreamPeerTCP.STATUS_CONNECTED:
			if not a[2]:
				c.put_data(("PET?%s ask %s
" % [a[4], a[5]]).to_utf8_buffer())
				a[2] = true
			var n := c.get_available_bytes()
			if n > 0:
				var got: Array = c.get_partial_data(n)
				if int(got[0]) == OK:
					buf.append_array(got[1])
					a[3] = buf
			done = buf.has(10)
		elif st != StreamPeerTCP.STATUS_CONNECTING:
			done = true
		if not done and Time.get_ticks_msec() - int(a[1]) > int(a[7]):
			done = true
		if not done:
			continue
		c.disconnect_from_host()
		_asks.erase(a)
		var out = null
		var nl := buf.find(10)
		if nl >= 0:
			var line := buf.slice(0, nl).get_string_from_utf8().strip_edges()
			var pre := "PET!%s " % a[4]
			if line.begins_with(pre):
				out = JSON.parse_string(line.substr(pre.length()))
		(a[6] as Callable).call(out)


func _process(_delta: float) -> void:
	if not _asks.is_empty():
		_poll_asks()
	if _server == null:
		return
	while _server.is_connection_available():
		_peers.append([_server.take_connection(), Time.get_ticks_msec(), ""])
	for p in _peers.duplicate():
		var c: StreamPeerTCP = p[0]
		c.poll()
		var n := c.get_available_bytes()
		if n > 0:
			p[2] += c.get_utf8_string(n)
		var line: String = p[2]
		if line.contains("\n"):
			line = line.get_slice("\n", 0).strip_edges()
			if line.begins_with("PET?%s ask " % pet_id):
				var rep = answer.call(line.substr(9 + pet_id.length())) if answer.is_valid() else null
				c.put_data(("PET!%s %s
" % [pet_id, rep if rep is String else "null"]).to_utf8_buffer())
			elif line.begins_with("PET?%s" % pet_id) and (line.length() == 4 + pet_id.length() or line[4 + pet_id.length()] == " "):
				c.put_data(("PET!%s\n" % pet_id).to_utf8_buffer())
				knocked.emit(line.substr(5 + pet_id.length()).strip_edges())
			else:
				c.put_data("?\n".to_utf8_buffer())
			c.disconnect_from_host()
			_peers.erase(p)
		elif Time.get_ticks_msec() - int(p[1]) > 3000 or c.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			c.disconnect_from_host()
			_peers.erase(p)


func _exit_tree() -> void:
	if _server != null:
		_server.stop()
		_server = null
