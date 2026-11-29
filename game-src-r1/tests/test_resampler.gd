extends Node


func test_stereo_48k_to_mono_16k():
	var rec := AudioStreamWAV.new()
	rec.format = AudioStreamWAV.FORMAT_16_BITS
	rec.stereo = true
	rec.mix_rate = 48000
	var data := PackedByteArray()
	data.resize(480 * 4)
	for i in 480:
		data.encode_s16(i * 4, 1000)
		data.encode_s16(i * 4 + 2, 1000)
	rec.data = data
	var out := PcmResampler.to_mono(rec, 16000, 2)
	return out.size() == 320 and out.decode_s16(0) == 1000 and out.decode_s16(318) == 1000


func test_empty_recording():
	var rec := AudioStreamWAV.new()
	rec.stereo = true
	rec.mix_rate = 48000
	return PcmResampler.to_mono(rec, 16000, 2).size() == 0


func test_mic_attached():
	return Voice.has_node("Mic") and AudioServer.get_bus_index("Mic") != -1