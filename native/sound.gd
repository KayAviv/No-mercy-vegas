extends Node

const RATE := 22050.0
const DT := 1.0 / RATE
var _player := AudioStreamPlayer.new()
var _playback: AudioStreamGeneratorPlayback
var _rng := RandomNumberGenerator.new()
var _hz := 14.0
var _target_hz := 14.0
var _speed := 0.0
var _rain := 0.0
var _slip := 0.0
var _rev := 0.0
var _squeal := 0.0
var _rattle := 0.0
var _wet := 0.0
var _skid := 0.0
var _low := 0.0
var _left := 0.0
var _right := 0.0
var _volume := 0.0
var _gear := 0
var _cut := 0.0
var _buffer := PackedVector2Array()

func _ready() -> void:
 var generator := AudioStreamGenerator.new()
 generator.mix_rate = RATE
 generator.buffer_length = 0.125
 _player.stream = generator
 _player.volume_db = -3.
 add_child(_player)
 _player.play()
 _playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
 _fill()

func update_sound(speed: float, slip: float, rain: float) -> void:
 var s := absf(speed)
 _speed = clampf(s / 48., 0., 1.)
 _rain = clampf(rain, 0., 1.)
 _slip = smoothstep(.057, .39, absf(slip)) * smoothstep(2., 11., s)
 var thresholds := [0., 12., 22., 33., 46., 62.]
 var previous := _gear
 while _gear < 5 and s > thresholds[_gear+1]:
  _gear += 1
 while _gear > 0 and s < thresholds[_gear]-1.75:
  _gear -= 1
 if previous != _gear:
  _cut = 1.
 var factors := [7.4,4.1,2.83,2.08,1.56,1.17]
 _target_hz = clampf(14. + s*float(factors[_gear]) + _slip*18.,14.,122.)

func _process(_delta: float) -> void:
 _fill()

func _fill() -> void:
 if not is_instance_valid(_playback):
  return
 var count := mini(_playback.get_frames_available(), 4096)
 if count <= 0:
  return
 _buffer.resize(count)
 for j in count:
  _hz += (_target_hz-_hz)*.00055
  _skid += (_slip-_skid)*.001
  _wet += (_rain-_wet)*.0003
  _volume += (.107+.128*_speed-_volume)*.0005
  _cut = maxf(0., _cut-8.*DT)
  var l := _rng.randf_range(-1.,1.)
  var r := _rng.randf_range(-1.,1.)
  _low += (l+r-_low)*.044
  _left += (l-_left)*.42
  _right += (r-_right)*.42
  _rattle += (_low-_rattle)*.008
  _rev += TAU * DT * _hz * (.5 + _rattle*.08)
  if _rev > TAU:
   _rev -= TAU
  var tone := sin(_rev*8.)+.5*sin(_rev*4.+.45)+.41*sin(_rev*3.)+.27*sin(_rev*16.+.78)
  var motor := _volume*(1.-_cut*.71)*tanh(tone+_low*1.4)
  motor += _low*(.08+.14*_speed+.45*_cut)
  _squeal += TAU * DT * (1160.+230.*_skid+_low*236.+_rattle*1400.)
  if _squeal>TAU:
   _squeal -= TAU
  var skid := _skid*(.065*sin(_squeal)+.025*sin(_squeal*2.)+.098*(_left+_right))
  var wet := .051*_wet+.041*_speed
  _buffer[j] = Vector2(motor+skid+wet*(l-.59*_left)+.11*_speed*_left,motor+skid+wet*(r-.59*_right)+.11*_speed*_right)
 _playback.push_buffer(_buffer)
