function out = lr_fhss_repetition(bits, CR)
    %LR_FHSS_REPETITION Repeat coded bits according to LR-FHSS code rate
    %   CR = 1/3 → 3 total copies (no puncturing)
    %   CR = 1/6 → 6 total copies

    if ~(CR == 1/3 || CR == 1/6)
        error('CR must be 1/3 or 1/6');
    end

    copies = round(1/CR);   % 3 or 6 copies in total

    % Repeat across columns then flatten back to a column vector
    out = repmat(bits(:).', copies, 1).';
    out = out(:);
end
