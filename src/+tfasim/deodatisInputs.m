function inputs = deodatisInputs(simulation, prescribedCoherence, prescribedPhaseDeg, randomStream)
    % deodatisInputs Generate two real, jointly stationary input realizations.
    % The columns are MAP and EtCO2 (mmHg). Coherence and relative phase apply
    % within each prescribed band and the marginal PSDs are one-sided per Hz.
    arguments
        simulation (1,1) struct
        prescribedCoherence (1,:) double {mustBeInRange(prescribedCoherence, 0, 1)}
        prescribedPhaseDeg (1,:) double
        randomStream (1,1) RandStream
    end

    sampleCount = round(simulation.fs * simulation.durationSeconds);
    fftSpacingHz = simulation.fs / sampleCount;
    synthesisSpacingHz = 2 * fftSpacingHz;

    % The two staggered grids occupy the odd and even positive FFT bins.
    % DC and the Nyquist frequency are excluded from the random-phase sum.
    sharedBins = (1:2:sampleCount/2-1).';
    privateBins = (2:2:sampleCount/2-1).';
    sharedFrequencyHz = fftSpacingHz * sharedBins;
    privateFrequencyHz = fftSpacingHz * privateBins;
    sharedPower = inputPowerAt(simulation, sharedFrequencyHz);
    privatePower = inputPowerAt(simulation, privateFrequencyHz);
    [sharedCoherence, sharedPhaseDeg] = couplingAt(simulation, sharedFrequencyHz, ...
        prescribedCoherence, prescribedPhaseDeg);
    privateCoherence = couplingAt(simulation, privateFrequencyHz, prescribedCoherence, prescribedPhaseDeg);

    sharedPhase = exp(2i * pi * rand(randomStream, numel(sharedBins), 1));
    privatePhase = exp(2i * pi * rand(randomStream, numel(privateBins), 1));
    imposedPhase = exp(1i * deg2rad(sharedPhaseDeg));

    % For one-sided PSD P, a real cosine has amplitude sqrt(2 P Delta f).
    % A positive-frequency IFFT coefficient represents half that amplitude.
    fftScale = sampleCount * sqrt(synthesisSpacingHz / 2);
    positiveCoefficients = complex(zeros(sampleCount/2 + 1, 2));
    positiveCoefficients(sharedBins + 1, 1) = fftScale * sqrt(sharedPower(:, 1)) .* sharedPhase;
    % The triangular factor allocates c P_CO2 to the shared process and
    % (1-c) P_CO2 to the independent process. A positive angle makes CO2 lead.
    sharedCo2 = sqrt(sharedPower(:, 2) .* sharedCoherence) .* imposedPhase;
    privateCo2 = sqrt(privatePower(:, 2) .* (1 - privateCoherence));
    positiveCoefficients(sharedBins + 1, 2) = fftScale * sharedCo2 .* sharedPhase;
    positiveCoefficients(privateBins + 1, 2) = fftScale * privateCo2 .* privatePhase;
    coefficients = [positiveCoefficients; conj(positiveCoefficients(end-1:-1:2, :))];
    inputs = ifft(coefficients, [], 1, "symmetric");
end

function power = inputPowerAt(simulation, frequencyHz)
    power = interp1(simulation.referenceFrequencyHz, simulation.referenceInputPsd, frequencyHz, "linear", 0);
    outsideSupport = frequencyHz < simulation.powerSupportHz(1) | frequencyHz > simulation.powerSupportHz(2);
    power(outsideSupport, :) = 0;
end

function [coherence, phaseDeg] = couplingAt(simulation, frequencyHz, bandCoherence, bandPhaseDeg)
    coherence = zeros(size(frequencyHz));
    phaseDeg = zeros(size(frequencyHz));
    edgesHz = simulation.frequencyBandEdgesHz;
    for bandIndex = 1:numel(bandCoherence)
        inBand = frequencyHz >= edgesHz(bandIndex) & frequencyHz < edgesHz(bandIndex + 1);
        coherence(inBand) = bandCoherence(bandIndex);
        if bandCoherence(bandIndex) > 0
            phaseDeg(inBand) = bandPhaseDeg(bandIndex);
        end
    end
end
