function [coherence, phaseDeg] = bandInputCoupling(spectra, bandEdgesHz)
    % bandInputCoupling Mean coherence and circular mean relative phase by band.
    % Returns row vectors ordered from the lowest to the highest band.
    arguments
        spectra (1,1) struct
        bandEdgesHz (:,1) double
    end

    binCoherence = tfa.inputCoherence(spectra);
    binPhase = angle(spectra.mapCo2);
    bandCount = numel(bandEdgesHz) - 1;
    coherence = NaN(1, bandCount);
    phaseDeg = NaN(1, bandCount);
    for bandIndex = 1:bandCount
        inBand = spectra.frequencyHz >= bandEdgesHz(bandIndex) ...
            & spectra.frequencyHz < bandEdgesHz(bandIndex + 1);
        coherence(bandIndex) = mean(binCoherence(inBand), 1, "omitnan");
        phaseDeg(bandIndex) = rad2deg(angle(mean(exp(1i * binPhase(inBand)), 1, "omitnan")));
    end
end
