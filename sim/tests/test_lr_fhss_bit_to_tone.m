clear; clc;

fprintf('LR-FHSS Bit-to-Tone Mapping Test\n');
fprintf('--------------------------------\n');

bitsPerTone = 6;

%% Test 1: Length check
bits = uint8(randi([0 1], 60, 1));   % 10 symbols
tone = lr_fhss_bit_to_tone(bits, bitsPerTone);

assert(numel(tone) == 10, 'Tone count mismatch');
fprintf('Test 1 PASS: correct tone count\n');

%% Test 2: Determinism
tone1 = lr_fhss_bit_to_tone(bits, bitsPerTone);
tone2 = lr_fhss_bit_to_tone(bits, bitsPerTone);

assert(isequal(tone1, tone2), 'Non-deterministic mapping');
fprintf('Test 2 PASS: deterministic behavior\n');

%% Test 3: Known mapping
bits = uint8([1 0 1 1 0 1].');  % binary 101101
tone = lr_fhss_bit_to_tone(bits, bitsPerTone);

assert(tone == 45, 'Known mapping failed');
fprintf('Test 3 PASS: known mapping correct\n');

%% Test 4: Range check
bits = uint8(randi([0 1], 600, 1));
tone = lr_fhss_bit_to_tone(bits, bitsPerTone);

assert(all(tone >= 0 & tone < 2^bitsPerTone), 'Tone index out of range');
fprintf('Test 4 PASS: tone indices in valid range\n');

fprintf('--------------------------------\n');
fprintf('ALL BIT-TO-TONE TESTS PASSED ✓\n');
