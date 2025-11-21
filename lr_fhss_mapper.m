function tone_idx = lr_fhss_mapper(bits, bitsPerTone)
    % bitsPerTone = 6 for 1kbps mode
    % bitsPerTone = 5 for 137bps mode

    N = length(bits);
    if mod(N, bitsPerTone) ~= 0
        error('Bit vector length is not divisible by bitsPerTone');
    end

    numTones = N / bitsPerTone;
    tone_idx = zeros(numTones, 1);

    for k = 1:numTones
        segment = bits((k-1)*bitsPerTone + (1:bitsPerTone));
        val = bi2de(segment.', 'left-msb');
        tone_idx(k) = val;
    end
end
