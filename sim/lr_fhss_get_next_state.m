function [hop_idx, lfsr_state] = lr_fhss_get_next_state(lfsr_state, params)

while true
    % PN9: x^9 + x^5 + 1 (right shift)
    fb = bitxor(bitand(lfsr_state,1), ...
                bitand(bitshift(lfsr_state,-4),1));

    lfsr_state = bitshift(lfsr_state,-1);
    lfsr_state = bitor(lfsr_state, bitshift(uint16(fb), params.hop_lfsr_bits-1));
    lfsr_state = bitand(lfsr_state, 2^params.hop_lfsr_bits - 1);

    cand = double(lfsr_state);

    % rejection to avoid modulo bias
    max_ok = floor((2^params.hop_lfsr_bits) / params.num_phys_ch) ...
             * params.num_phys_ch;

    if cand < max_ok
        hop_idx = mod(cand, params.num_phys_ch);
        return
    end
end
end
