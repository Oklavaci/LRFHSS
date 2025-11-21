function physTone = lr_fhss_hopping(tone_idx, hopSeed)
    % tone_idx : vector of logical tone indices (0..63)
    % hopSeed  : uint16 seed
    % returns physTone : vector of physical tones (0..511)

    Ntones = 512;
    L = length(tone_idx);
    physTone = zeros(L,1);

    % 14-bit LFSR stored in 16bit container
    lfsr = uint16(bitand(hopSeed, uint16(16383)));  % 16383 = 0x3FFF

    for k = 1:L
        % hop offset
        hop = mod(double(lfsr), Ntones);

        % apply hopping
        physTone(k) = mod(tone_idx(k) + hop, Ntones);

        % update LFSR
        % taps: bit14, bit13, bit12, bit2 (1-based)
        b14 = bitshift(lfsr, -13);
        b13 = bitshift(lfsr, -12);
        b12 = bitshift(lfsr, -11);
        b2  = bitshift(lfsr, -1);

        fb = bitxor(bitxor(bitand(b14,1), bitand(b13,1)), ...
             bitxor(bitand(b12,1), bitand(b2,1)));

        % shift left
        lfsr = bitand(bitshift(lfsr,1), uint16(16383)); % keep 14 bits

        % insert feedback at LSB
        lfsr = bitor(lfsr, uint16(fb));
    end
end
