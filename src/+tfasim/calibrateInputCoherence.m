function calibration = calibrateInputCoherence(simulation, measuredCoherenceGrid, medianPhaseDeg, ...
    prescribedGrid, pilotSeeds, recordSeconds, window, overlapSamples, smoothingKernel)
    % calibrateInputCoherence Map measured band targets to nominal synthesis values.
    % Each column of measuredCoherenceGrid covers one band's observed IQR.
    % Use the same pilot seeds at every setting to reduce interpolation noise.
    arguments
        simulation (1,1) struct
        measuredCoherenceGrid (:,:) double
        medianPhaseDeg (1,:) double
        prescribedGrid (:,1) double
        pilotSeeds (:,1) double
        recordSeconds (1,1) double
        window (:,1) double
        overlapSamples (1,1) double
        smoothingKernel (1,:) double
    end

    bandCount = size(measuredCoherenceGrid, 2);
    medianRow = ceil(size(measuredCoherenceGrid, 1)/2);
    measuredMedians = measuredCoherenceGrid(medianRow, :);
    cropSamples = round(recordSeconds * simulation.fs);
    estimateMedian = @(coherence) estimateRealized(simulation, coherence, medianPhaseDeg, ...
        pilotSeeds, cropSamples, window, overlapSamples, smoothingKernel);

    % First estimate a provisional reference by changing all bands together.
    jointPilotMedians = NaN(numel(prescribedGrid), bandCount);
    for gridIndex = 1:numel(prescribedGrid)
        coherence = repmat(prescribedGrid(gridIndex), 1, bandCount);
        jointPilotMedians(gridIndex, :) = estimateMedian(coherence);
    end
    pilotReference = NaN(1, bandCount);
    for bandIndex = 1:bandCount
        pilotReference(bandIndex) = prescribedAt(measuredMedians(bandIndex), ...
            jointPilotMedians(:, bandIndex), prescribedGrid);
    end

    % Refine each band's curve while holding the other bands at that reference.
    bandPilotMedians = NaN(numel(prescribedGrid), bandCount);
    prescribedCoherenceGrid = NaN(size(measuredCoherenceGrid));
    for bandIndex = 1:bandCount
        for gridIndex = 1:numel(prescribedGrid)
            coherence = pilotReference;
            coherence(bandIndex) = prescribedGrid(gridIndex);
            realizedMedians = estimateMedian(coherence);
            bandPilotMedians(gridIndex, bandIndex) = realizedMedians(bandIndex);
        end
        prescribedCoherenceGrid(:, bandIndex) = prescribedAt(measuredCoherenceGrid(:, bandIndex), ...
            bandPilotMedians(:, bandIndex), prescribedGrid);
    end

    reference = prescribedCoherenceGrid(medianRow, :);
    calibration = struct("prescribedGrid", prescribedGrid, "jointPilotMedians", jointPilotMedians, ...
        "bandPilotMedians", bandPilotMedians, "pilotReference", pilotReference, ...
        "prescribedCoherenceGrid", prescribedCoherenceGrid, "referenceCoherence", reference, ...
        "referenceRealizedCoherence", estimateMedian(reference));
end

function realized = estimateRealized(simulation, prescribedCoherence, phaseDeg, ...
    seeds, cropSamples, window, overlapSamples, smoothingKernel)
    byTrial = NaN(numel(seeds), numel(prescribedCoherence));
    for trialIndex = 1:numel(seeds)
        randomStream = RandStream("mt19937ar", Seed=seeds(trialIndex));
        inputs = tfasim.deodatisInputs(simulation, prescribedCoherence, phaseDeg, randomStream);
        crop = inputs(1:cropSamples, :);
        crop = crop - mean(crop, 1);
        spectra = tfa.welchSpectra(crop, window, overlapSamples, simulation.fs, smoothingKernel);
        byTrial(trialIndex, :) = tfa.bandInputCoupling(spectra, simulation.frequencyBandEdgesHz);
    end
    realized = median(byTrial, 1, "omitnan");
end

function prescribed = prescribedAt(measured, realized, prescribedGrid)
    % Invert the pilot curve after flattening downward fluctuations from finite sampling.
    [realizedUnique, firstIndex] = unique(cummax(realized, 1), "stable");
    clipped = min(max(measured, realizedUnique(1)), realizedUnique(end));
    if isscalar(realizedUnique)
        prescribed = zeros(size(clipped));
    else
        prescribed = interp1(realizedUnique, prescribedGrid(firstIndex), clipped, "linear");
    end
end
