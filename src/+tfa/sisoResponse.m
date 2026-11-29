function response = sisoResponse(crossSpectrum, inputPower, diagonalEpsilon)
    % sisoResponse One-input transfer function: cross-spectrum divided by input power.
    % The cross-spectrum uses the convention conj(input FFT) times output FFT.
    % Input power is floored at diagonalEpsilon so a bin with no power does not divide by zero.
    arguments
        crossSpectrum
        inputPower
        diagonalEpsilon (1,1) double = eps
    end

    response = crossSpectrum ./ max(real(inputPower), diagonalEpsilon);
end
