function tone_idx = lr_fhss_bit_to_tone(bits, bitsPerTone)
% bits: column vector of 0/1
% bitsPerTone: e.g. 6
% tone_idx: column vector of integers [0 .. 2^bitsPerTone-1]

bits = uint8(bits(:));

if mod(numel(bits), bitsPerTone) ~= 0
    error('Bit length must be divisible by bitsPerTone');
end

Nsym = numel(bits) / bitsPerTone;
tone_idx = zeros(Nsym, 1, 'uint16');

for k = 1:Nsym
    b = bits((k-1)*bitsPerTone + (1:bitsPerTone));
    tone_idx(k) = bi2de(b.', 'left-msb');
end
end
