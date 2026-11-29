class_name PcmResampler
extends RefCounted


static func to_mono(rec: AudioStreamWAV, target_rate: int, bytes_per_sample: int) -> PackedByteArray:
	var data := rec.data
	var channels := 1
	if rec.stereo:
		channels += 1
	var frame_bytes := bytes_per_sample * channels
	var frames: int = data.size() / frame_bytes
	var mono := PackedFloat32Array()
	mono.resize(frames)
	for i in frames:
		var sum := 0.0
		for c in channels:
			sum += data.decode_s16(i * frame_bytes + c * bytes_per_sample)
		mono[i] = sum / channels
	var ratio := float(rec.mix_rate) / float(target_rate)
	var out_frames := int(frames / ratio)
	var out := PackedByteArray()
	out.resize(out_frames * bytes_per_sample)
	for j in out_frames:
		var pos := j * ratio
		var i0 := int(pos)
		var i1 := mini(i0 + 1, frames - 1)
		out.encode_s16(j * bytes_per_sample, int(lerpf(mono[i0], mono[i1], pos - i0)))
	return out