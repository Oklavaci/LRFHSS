function out = lr_fhss_repetition(bits, CR)
    if CR == 1/3
        reps = 2;   % 2 copies = 3 total? NO → LR-FHSS defines CR differently
    elseif CR == 1/6
        reps = 3;
    else
        error('CR must be 1/3 or 1/6');
    end
    out = repmat(bits.', reps+1, 1).';
end
