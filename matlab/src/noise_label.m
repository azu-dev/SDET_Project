function s = noise_label(alpha_c)
% NOISE_LABEL Short text describing the noise model, for titles and printouts.
    if alpha_c == 0
        s = 'Laplacian noise';
    else
        s = sprintf('S\\alpha S noise, \\alpha_c = %.1f', alpha_c);
    end
end
