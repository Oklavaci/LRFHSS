function [physTone, details] = lr_fhss_tx_bits(payload_bits, cfg)
%LR_FHSS_TX_BITS End-to-end LR-FHSS bit processing
%   [physTone, details] = lr_fhss_tx_bits(payload_bits, cfg) runs the
%   transmitter-side PHY processing chain defined for LR-FHSS:
%       whitening → convolutional encoding → repetition coding →
%       interleaving → bit-to-tone mapping → pseudo-random hopping.
%
%   Inputs
%       payload_bits : column or row vector of raw payload bits (0/1)
%       cfg          : struct with optional fields
%                        .codeRate     – repetition code rate (1/3 or 1/6)
%                        .interleaveN  – interleaver block size
%                                          (48 for 1 kbps, 96 for 137 bps)
%                        .bitsPerTone  – 6 (1 kbps) or 5 (137 bps)
%                        .hopSeed      – uint16 hop seed (typically from
%                                         DevAddr + frame counter)
%
%   Outputs
%       physTone : column vector of physical tone indices (0..511)
%       details  : struct containing intermediate bit streams for
%                  debugging/inspection (whitened, encoded, etc.)

    arguments
        payload_bits (:,1) {mustBeNumeric}
        cfg.codeRate (1,1) double {mustBeMember(cfg.codeRate, [1/3, 1/6])} = 1/3
        cfg.interleaveN (1,1) double {mustBeMember(cfg.interleaveN, [48, 96])} = 48
        cfg.bitsPerTone (1,1) double {mustBeMember(cfg.bitsPerTone, [5, 6])} = 6
        cfg.hopSeed (1,1) uint16 = uint16(1)
    end

    % Ensure column vector of logical bits
    details.payload_bits = logical(payload_bits(:));

    % Whitening (PN9)
    details.whitened_bits = lr_fhss_whiten(details.payload_bits);

    % Convolutional encoder (rate 1/2, K = 5)
    details.conv_bits = lr_fhss_conv_encoder(details.whitened_bits);

    % Repetition coding (code rate 1/3 or 1/6 as defined by LR-FHSS)
    details.rep_bits = lr_fhss_repetition(details.conv_bits, cfg.codeRate);

    % Pad to full interleaver blocks
    rem_interleave = mod(numel(details.rep_bits), cfg.interleaveN);
    if rem_interleave ~= 0
        pad = cfg.interleaveN - rem_interleave;
        details.rep_bits = [details.rep_bits; zeros(pad, 1, 'like', details.rep_bits)];
    end

    % Interleaving (block-wise)
    details.interleaved_bits = lr_fhss_full_interleave(details.rep_bits, cfg.interleaveN);

    % Pad to whole tones before mapping
    details.interleaved_bits = padBitsForMapper(details.interleaved_bits, cfg.bitsPerTone);

    % Bit-to-tone mapping (logical tone indices 0..63)
    details.tone_idx = lr_fhss_mapper(details.interleaved_bits, cfg.bitsPerTone);

    % Pseudo-random hopping to physical tones (0..511)
    physTone = lr_fhss_hopping(details.tone_idx, cfg.hopSeed);
end
