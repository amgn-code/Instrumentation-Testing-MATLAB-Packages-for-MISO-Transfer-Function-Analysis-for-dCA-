function spectra = welchSpectra(channels, window, overlapSamples, fs, smoothingKernel)
    % Columns are MAP, CO2, and optionally CBV.
    channelCount = size(channels, 2);

    fftLength = numel(window);
    [power, frequencyHz] = pwelch(channels, window, overlapSamples, fftLength, fs);

    % Keep the notebook's conj(input FFT) times output FFT convention.
    crossSpectra = cpsd(channels(:, 2), channels(:, 1), ...
        window, overlapSamples, fftLength, fs);
    if channelCount == 3
        crossSpectra(:, 2) = cpsd(channels(:, 3), channels(:, 1), ...
            window, overlapSamples, fftLength, fs);
        crossSpectra(:, 3) = cpsd(channels(:, 3), channels(:, 2), ...
            window, overlapSamples, fftLength, fs);
    end

    products = conv2([power, crossSpectra], smoothingKernel(:), "same");

    spectra.frequencyHz = frequencyHz;
    spectra.mapPower = real(products(:, 1));
    spectra.co2Power = real(products(:, 2));
    if channelCount == 3
        spectra.cbvPower = real(products(:, 3));
    end

    spectra.mapCo2 = products(:, channelCount + 1);
    if channelCount == 3
        spectra.mapCbv = products(:, 5);
        spectra.co2Cbv = products(:, 6);
    end
end
