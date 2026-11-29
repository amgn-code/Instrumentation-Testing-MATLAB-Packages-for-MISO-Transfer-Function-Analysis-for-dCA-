function coherence = inputCoherence(spectra)
    % Raw magnitude-squared coherence between MAP and CO2.
    coherence = abs(spectra.mapCo2).^2./(spectra.mapPower.*spectra.co2Power);
end
