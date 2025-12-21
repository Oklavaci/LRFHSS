clear; clc;

fprintf('LR-FHSS Message Builder Integration Test\n');
fprintf('----------------------------------------\n');

%% Step 0: Test payload (64 bits)
payload_bits = uint8(repmat([1;0], 32, 1));  % 1010... (64 bits)
assert(numel(payload_bits) == 64);

%% Step 1: Bits → bytes (for CRC / whitening)
payload_bytes = uint8(reshape(payload_bits, 8, []).');
payload_bytes = bi2de(payload_bytes, 'left-msb');

%% Step 2: CRC16
crc = lr_fhss_payload_crc16(payload_bytes, numel(payload_bytes));
crc_bytes = uint8([bitshift(crc,-8); bitand(crc,255)]);

%% Step 3: Append CRC
msg_bytes = [payload_bytes; crc_bytes];

%% Step 4: Whitening
white_bytes = lr_fhss_payload_whitening(msg_bytes, numel(msg_bytes));

%% Step 5: Bytes → bits
white_bits = reshape(de2bi(white_bytes, 8, 'left-msb').', [], 1);

assert(numel(white_bits) == 80, 'Whitened bit length mismatch');

%% Step 6: Convolutional encoding (1/3)
[fec_bits, ~] = lr_fhss_conv_encode_1_3(white_bits, 0);
assert(numel(fec_bits) == 240, 'FEC output length mismatch');

%% Step 7: Interleaving
Nblock = 48;
int_bits = lr_fhss_payload_interleave(fec_bits, Nblock);
assert(numel(int_bits) == 240, 'Interleaver length mismatch');

%% Step 8: Determinism check
int_bits2 = lr_fhss_payload_interleave( ...
    lr_fhss_conv_encode_1_3(white_bits,0), Nblock);

assert(isequal(int_bits, int_bits2), 'Non-deterministic behavior');

%% Final sanity checks
assert(any(int_bits ~= 0), 'All-zero output is suspicious');

fprintf('----------------------------------------\n');
fprintf('MESSAGE BUILDING INTEGRATION TEST PASSED ✓\n');
