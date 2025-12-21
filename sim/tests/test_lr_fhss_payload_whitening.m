clear; clc;

fprintf('LR-FHSS Payload Whitening Test\n');
fprintf('-------------------------------\n');

%% Test 1: Deterministic output
payload = uint8([0 0 0 0 0 0 0 0]);   % easy to inspect
w1 = lr_fhss_payload_whitening(payload, numel(payload));
w2 = lr_fhss_payload_whitening(payload, numel(payload));

assert(isequal(w1, w2), 'Determinism test FAILED');
fprintf('Test 1 PASS: deterministic output\n');

fprintf('Whitened bytes: ');
fprintf('%02X ', w1);
fprintf('\n');

%% Test 2: Reversibility (whitening is its own inverse)
payload = uint8([1 2 3 4 5 6 7 8]);
w  = lr_fhss_payload_whitening(payload, numel(payload));
uw = lr_fhss_payload_whitening(w, numel(w));

assert(isequal(payload(:), uw(:)), 'Reversibility test FAILED');
fprintf('Test 2 PASS: reversibility confirmed\n');

%% Test 3: Non-trivial transformation
payload = uint8([255 255 255 255]);
w = lr_fhss_payload_whitening(payload, numel(payload));

assert(~isequal(payload(:), w(:)), 'Whitening has no effect');
fprintf('Test 3 PASS: whitening is non-trivial\n');

%% Test 4: Empty input
payload = uint8([]);
w = lr_fhss_payload_whitening(payload, 0);

assert(isempty(w), 'Empty-input test FAILED');
fprintf('Test 4 PASS: empty input handled correctly\n');

fprintf('-------------------------------\n');
fprintf('ALL WHITENING TESTS PASSED ✓\n');
