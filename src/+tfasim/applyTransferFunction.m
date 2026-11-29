function output = applyTransferFunction(signal, fs, complexFunction)
    % applyTransferFunction Multiply the signal's spectrum by H(f). Needs an even length.
    sampleCount = numel(signal);
    assert(mod(sampleCount, 2) == 0, "tfasim:applyTransferFunction", ...
        "The signal length must be even.");

    positiveHz = (0:sampleCount / 2).' * fs / sampleCount;
    H = complexFunction(positiveHz);
    H = H(:);
    H(1) = 0;                                   % No response at DC (the mean is removed anyway)
    H(end) = real(H(end));                      % Nyquist bin must be real
    fullH = [H; conj(flipud(H(2:end - 1)))];    % Hermitian symmetry gives a real output
    output = real(ifft(fft(signal) .* fullH));
end
