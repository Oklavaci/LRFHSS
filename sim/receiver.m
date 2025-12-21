% receiver

bitsPerTone = 6;
y = rx_lr_fhss_tone_to_bit(tx_tones, bitsPerTone);

payload_bitlen = 64;
Nblock = 48;
[payload_rx, crc_ok] = rx_lr_fhss_message_demodulator(y, payload_bitlen, Nblock);

isequal(payload_rx, payload_bits)