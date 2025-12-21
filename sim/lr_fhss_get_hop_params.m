function [hop_params, lfsr_state] = lr_fhss_get_hop_params(params, hop_sequence_id)

% Implementation is Not Semtech-exact
% Semtech does NOT use a pure PN9 seed directly equal to hop_sequence_id
% In the reference, the seed is mixed / whitened (DevAddr, FCnt, CRC, etc.)
% For testing capability this version is used but for spec compliance this version is not exact

hop_params = struct();
hop_params.grid_spacing_hz = params.grid_spacing_hz;
hop_params.num_phys_ch     = params.num_phys_ch;

% PN9-style LFSR seed (as reference does)
lfsr_state = uint16(bitand(hop_sequence_id, 2^params.hop_lfsr_bits - 1));
if lfsr_state == 0
    lfsr_state = uint16(1);   % avoid zero lock
end
end
