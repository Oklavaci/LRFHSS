function [tx_tones, frame] = lr_fhss_build_frame(params, hop_sequence_id, data_in)
% data_in : uint8 payload bytes
% frame   : struct with all pre-waveform outputs

%% ---- Process params (sizes, hops) ----

%% ---- Payload → CRC16 ----
crc = lr_fhss_payload_crc16(data_in, numel(data_in));
crc_bytes = uint8([bitshift(crc,-8); bitand(crc,255)]); 
msg_bytes = [data_in(:); crc_bytes]; %append
    
%% ---- Whitening ----
white_bytes = lr_fhss_payload_whitening(msg_bytes, numel(msg_bytes), 1);
white_bits = reshape(de2bi(white_bytes, 8, 'left-msb').', [], 1); % Bytes → bits 

%% ---- Convolutional encoding (1/3) ----
[fec_bits, ~] = lr_fhss_conv_encode_1_3(white_bits, 0);

%% ---- Interleaving ----
%% ---- Ensure interleaver block alignment ----
Nblock = params.interleave_blk;

L = numel(fec_bits);
rem = mod(L, Nblock);

if rem ~= 0
    pad = Nblock - rem;
    fec_bits = [fec_bits; zeros(pad,1,'uint8')];
end

%% ---- Interleaving ----
int_bits = lr_fhss_payload_interleave(fec_bits, Nblock);


%% ---- Bit → tone mapping ----
tone_idx = lr_fhss_bit_to_tone(int_bits, params.bits_per_tone);
tx_tones = tone_idx;

%% ---- Hopping ----
[~, lfsr_state] = lr_fhss_get_hop_params(params, hop_sequence_id);

Nhops = numel(tone_idx);
hop_idx = zeros(Nhops,1);
freq_hz = zeros(Nhops,1);

for k = 1:Nhops
    [hop_idx(k), lfsr_state] = lr_fhss_get_next_state(lfsr_state, params);
    freq_hz(k) = lr_fhss_get_next_freq(hop_idx(k), params, params.fc);
end

%% ---- Output frame (pre-waveform) ----
frame = struct();
frame.tone_idx = tone_idx;
frame.hop_idx  = hop_idx;
frame.freq_hz  = freq_hz;
frame.num_hops = Nhops;
frame.T_hop = 102.4e-3;
frame.T_tone = frame.T_hop/8;


end
