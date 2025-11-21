function wbits = lr_fhss_whiten(bits)
    % PN9 LFSR: x^9 + x^5 + 1
    % Initial state: 0x1FF (9 ones)
    lfsr = uint16(0x1FF);
    wbits = zeros(size(bits));

    for k = 1:length(bits)
        % whitening bit = LSB of LFSR
        w = bitand(lfsr, 1);
        wbits(k) = xor(bits(k), w);

        % compute feedback: bit9 XOR bit5
        b9 = bitshift(lfsr, -8);      % MSB
        b5 = bitshift(lfsr, -4);      % tap at bit 5
        feedback = bitxor(bitand(b9,1), bitand(b5,1));

        % shift right
        lfsr = bitshift(lfsr, -1);

        % insert new feedback into bit9 position
        lfsr = bitor(lfsr, bitshift(uint16(feedback), 8));
    end
end
