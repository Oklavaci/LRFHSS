clear; clc;

fprintf('LR-FHSS Conv Encoder 1/3 Tests\n');
fprintf('--------------------------------\n');

%% Test 1: Output length
in = uint8([1 0 1 0 1 0 1 0]);
[out, st] = lr_fhss_conv_encode_1_3(in);

assert(numel(out) == 3*numel(in), 'Output length incorrect');
fprintf('Test 1 PASS: output length correct\n');

%% Test 2: Determinism
[out1, st1] = lr_fhss_conv_encode_1_3(in, 0);
[out2, st2] = lr_fhss_conv_encode_1_3(in, 0);

assert(isequal(out1, out2), 'Encoder is not deterministic');
assert(st1 == st2, 'Final state mismatch');
fprintf('Test 2 PASS: deterministic behavior\n');

%% Test 3: Different input → different output
in2 = uint8([1 0 1 0 1 1 1 0]);   % one bit flipped
[out3, ~] = lr_fhss_conv_encode_1_3(in2, 0);

assert(~isequal(out1, out3), 'Encoder insensitive to input changes');
fprintf('Test 3 PASS: input sensitivity\n');

%% Test 4 (correct): Encoder resets when re-called
inA = uint8([1 0 1 0]);
inB = uint8([1 1 0 1]);

[outA, ~]  = lr_fhss_conv_encode_1_3(inA, 0);
[outB, ~]  = lr_fhss_conv_encode_1_3(inB, 0);
[outAB, ~] = lr_fhss_conv_encode_1_3([inA; inB], 0);

assert(~isequal([outA; outB], outAB), ...
    'Encoder should NOT preserve state across calls');
fprintf('Test 4 PASS: encoder reset behavior correct\n');


%% Test 5 (correct): Zero input produces zero output
in0 = uint8(zeros(16,1));
[out0, st0] = lr_fhss_conv_encode_1_3(in0, 0);

assert(all(out0 == 0), 'Zero-input test failed');
fprintf('Test 5 PASS: zero input maps to zero output\n');

fprintf('--------------------------------\n');
fprintf('ALL CONV ENCODER TESTS PASSED ✓\n');
