function bits = rx_lr_fhss_tone_to_bit(tone_idx, bitsPerTone)
% Inverse of lr_fhss_bit_to_tone
%
% tone_idx     : column vector of integers [0 .. 2^bitsPerTone-1]
% bitsPerTone  : e.g. 6
% bits         : column vector of 0/1 bits (MSB-first)

tone_idx = uint16(tone_idx(:));

bits = zeros(numel(tone_idx)*bitsPerTone, 1, 'uint8');

for k = 1:numel(tone_idx)
    b = de2bi(tone_idx(k), bitsPerTone, 'left-msb').';
    bits((k-1)*bitsPerTone + (1:bitsPerTone)) = uint8(b);
end
end
