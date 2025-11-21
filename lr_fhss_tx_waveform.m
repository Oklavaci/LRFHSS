function [tx, details] = lr_fhss_tx_waveform(payload_bits, phyCfg, wfCfg)
%LR_FHSS_TX_WAVEFORM End-to-end LR-FHSS transmitter to baseband samples
%   [tx, details] = lr_fhss_tx_waveform(payload_bits, phyCfg, wfCfg)
%   runs the bit processing chain (whitening → convolutional coding →
%   repetition → interleaving → mapping → hopping) and synthesizes a
%   baseband waveform using either tone or chirp hops.
%
%   Inputs
%       payload_bits : column or row vector of raw payload bits (0/1)
%       phyCfg       : struct with optional fields matching lr_fhss_tx_bits
%                        .codeRate     – 1/3 or 1/6
%                        .interleaveN  – 48 (1 kbps) or 96 (137 bps)
%                        .bitsPerTone  – 6 (1 kbps) or 5 (137 bps)
%                        .hopSeed      – uint16 hop seed
%       wfCfg        : struct describing waveform synthesis
%                        .Fs       – sample rate (Hz)
%                        .BW       – occupied bandwidth (Hz)
%                        .Tsym     – hop duration (s)
%                        .useChirp – optional logical, default false. When
%                                    true, generate chirp sweeps.
%                        .chirpBW  – optional chirp sweep per hop (Hz)
%                        .up       – optional logical for up/down chirp
%
%   Outputs
%       tx      : complex baseband samples of the LR-FHSS signal
%       details : struct with intermediate bit streams and tone indices
%
%   Example
%       phyCfg = struct('codeRate', 1/3, 'interleaveN', 48, ...
%                       'bitsPerTone', 6, 'hopSeed', uint16(12345));
%       wfCfg  = struct('Fs', 200e3, 'BW', 50e3, 'Tsym', 0.008);
%       [tx, details] = lr_fhss_tx_waveform(randi([0 1], 64, 1), phyCfg, wfCfg);

    arguments
        payload_bits (:,1) {mustBeNumeric}
        phyCfg.codeRate (1,1) double {mustBeMember(phyCfg.codeRate, [1/3, 1/6])} = 1/3
        phyCfg.interleaveN (1,1) double {mustBeMember(phyCfg.interleaveN, [48, 96])} = 48
        phyCfg.bitsPerTone (1,1) double {mustBeMember(phyCfg.bitsPerTone, [5, 6])} = 6
        phyCfg.hopSeed (1,1) uint16 = uint16(1)
        wfCfg.Fs (1,1) double {mustBePositive}
        wfCfg.BW (1,1) double {mustBePositive}
        wfCfg.Tsym (1,1) double {mustBePositive}
        wfCfg.useChirp (1,1) logical = false
        wfCfg.chirpBW (1,1) double {mustBeNonnegative} = 0
        wfCfg.up (1,1) logical = true
    end

    % Execute bit-level PHY chain and hopping
    [physTone, details] = lr_fhss_tx_bits(payload_bits, phyCfg);
    details.physTone = physTone;

    % Choose waveform generator
    if wfCfg.useChirp
        if wfCfg.chirpBW <= 0
            error('wfCfg.chirpBW must be positive when wfCfg.useChirp is true');
        end
        tx = lr_fhss_chirp_waveform(physTone, wfCfg.Fs, wfCfg.BW, wfCfg.Tsym, ...
                                    wfCfg.chirpBW, wfCfg.up);
    else
        tx = lr_fhss_waveform(physTone, wfCfg.Fs, wfCfg.BW, wfCfg.Tsym);
    end
end
