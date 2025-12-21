function [payload_bits, crc_ok] = rx_lr_fhss_message_demodulator( ...
    rx_bits, payload_bitlen, Nblock)
% LR-FHSS digital demodulator (up to message level)
%
% Inverts:
%   Interleaver → Conv(1/3) → Whitening → CRC16
%
% Inputs:
%   rx_bits          : column vector, interleaver output bits
%   payload_bitlen   : payload length in bits (e.g. 64)
%   Nblock           : interleaver block size (48 or 96)
%
% Outputs:
%   payload_bits     : recovered payload bits
%   crc_ok           : true if CRC16 passes

rx_bits = uint8(rx_bits(:));

%% ---------------------------
% 1. Deinterleaving
%% ---------------------------
L = numel(rx_bits);
if mod(L, Nblock) ~= 0
    error('rx_bits length must be multiple of Nblock');
end

% Interleaver dimensions
if Nblock == 48
    R = 6; C = 8;
elseif Nblock == 96
    R = 8; C = 12;
else
    error('Unsupported Nblock');
end

nBlocks = L / Nblock;
deint_bits = zeros(L,1,'uint8');

idx = 1;
for b = 1:nBlocks
    blk = rx_bits((b-1)*Nblock + (1:Nblock));
    M = reshape(blk, R, C);   % inverse of TX
    deint_bits(idx:idx+Nblock-1) = reshape(M.', [], 1);
    idx = idx + Nblock;
end

%% ---------------------------
% 2. Viterbi decode (rate 1/3, hard)
%% ---------------------------
% Build trellis from Semtech table
T = uint8([
    0 7; 3 4; 7 0; 4 3; 6 1; 5 2; 1 6; 2 5;
    1 6; 2 5; 6 1; 5 2; 7 0; 4 3; 0 7; 3 4;
    4 3; 7 0; 3 4; 0 7; 2 5; 1 6; 5 2; 6 1;
    5 2; 6 1; 2 5; 1 6; 3 4; 0 7; 4 3; 7 0;
    7 0; 4 3; 0 7; 3 4; 1 6; 2 5; 6 1; 5 2;
    6 1; 5 2; 1 6; 2 5; 0 7; 3 4; 7 0; 4 3;
    3 4; 0 7; 4 3; 7 0; 5 2; 6 1; 2 5; 1 6;
    2 5; 1 6; 5 2; 6 1; 4 3; 7 0; 3 4; 0 7
]);

nSym = numel(deint_bits)/3;
rx_sym = reshape(deint_bits, 3, []).';
rx_sym = rx_sym(:,1)*4 + rx_sym(:,2)*2 + rx_sym(:,3);

% Viterbi (hard-decision, full traceback)
numStates = 64;
INF = 1e9;

metric = INF*ones(numStates,1);
metric(1) = 0;   % start state = 0
prev_state = zeros(numStates, nSym);
prev_input = zeros(numStates, nSym);

for k = 1:nSym
    new_metric = INF*ones(numStates,1);
    for s = 0:numStates-1
        for u = 0:1
            s_next = bitand(bitshift(s,1)+u,63);
            out = T(s+1,u+1);
            dist = sum(bitxor(rx_sym(k), out));
            m = metric(s+1) + dist;
            if m < new_metric(s_next+1)
                new_metric(s_next+1) = m;
                prev_state(s_next+1,k) = s;
                prev_input(s_next+1,k) = u;
            end
        end
    end
    metric = new_metric;
end

% Traceback
[~, s] = min(metric);
dec_bits = zeros(nSym,1,'uint8');
for k = nSym:-1:1
    dec_bits(k) = prev_input(s,k);
    s = prev_state(s,k) + 1;
end

%% ---------------------------
% 3. De-whitening
%% ---------------------------
dec_bytes = reshape(dec_bits,8,[]).';
dec_bytes = bi2de(dec_bytes,'left-msb');
dec_bytes = lr_fhss_payload_whitening(dec_bytes, numel(dec_bytes));

%% ---------------------------
% 4. CRC16 check
%% ---------------------------
payload_bytes = dec_bytes(1:payload_bitlen/8);
rx_crc = uint16(dec_bytes(end-1))*256 + uint16(dec_bytes(end));

calc_crc = lr_fhss_payload_crc16(payload_bytes, numel(payload_bytes));
crc_ok = (rx_crc == calc_crc);

%% ---------------------------
% 5. Output payload bits
%% ---------------------------
payload_bits = reshape(de2bi(payload_bytes,8,'left-msb').',[],1);
end
