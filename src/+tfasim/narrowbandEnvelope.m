function z = narrowbandEnvelope(sampleCount, fs, cutoffHz)
    % narrowbandEnvelope Complex low-pass noise with unit power.
    % It is the envelope z(t) in  signal = A * real(z .* exp(1i*2*pi*f0*t)).
    white = randn(sampleCount, 1) + 1i * randn(sampleCount, 1);
    spectrum = fft(white);
    frequencies = (0:sampleCount - 1).' * fs / sampleCount;
    frequencies(frequencies >= fs / 2) = frequencies(frequencies >= fs / 2) - fs;   % two-sided axis
    spectrum(abs(frequencies) > cutoffHz) = 0;
    z = ifft(spectrum);
    z = z / sqrt(mean(abs(z).^2));
end
