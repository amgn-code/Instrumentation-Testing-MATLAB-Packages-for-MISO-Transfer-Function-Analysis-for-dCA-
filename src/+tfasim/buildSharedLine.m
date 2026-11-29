function [mapShared, co2Shared] = buildSharedLine(sharedFrequencyHz, amplitudeMap, amplitudeCo2, ...
        targetCoherence, targetPhaseDeg, timeSeconds, fs, sharedBandwidthHz)
    % buildSharedLine The line where MAP and CO2 both have content, with a chosen coherence and phase.
    %
    % Each input's content at this frequency is a slowly varying complex envelope z(t) riding on a carrier:
    %   z_MAP(t) = sqrt(rho) * s(t) + sqrt(1 - rho) * nMap(t)
    %   z_CO2(t) = exp(j*theta) * sqrt(rho) * s(t) + sqrt(1 - rho) * nCo2(t)
    % s is shared by both inputs; nMap and nCo2 are private to one input. All three are independent,
    % unit-power, narrowband random signals, so the content is partly common and partly not.
    % rho = sqrt(targetCoherence) and theta is the phase of CO2 relative to MAP (positive means CO2 leads).
    %
    % Random draws, in order: s, nMap, nCo2. Keep this order; it fixes every realization's signals.
    targetPhaseRad = deg2rad(targetPhaseDeg);
    rho = sqrt(targetCoherence);
    sampleCount = numel(timeSeconds);

    s = tfasim.narrowbandEnvelope(sampleCount, fs, sharedBandwidthHz);      % shared content
    nMap = tfasim.narrowbandEnvelope(sampleCount, fs, sharedBandwidthHz);   % private to MAP
    nCo2 = tfasim.narrowbandEnvelope(sampleCount, fs, sharedBandwidthHz);   % private to CO2

    envelopeMap = sqrt(rho) * s + sqrt(1 - rho) * nMap;
    envelopeCo2 = exp(1i * targetPhaseRad) * sqrt(rho) * s + sqrt(1 - rho) * nCo2;

    carrier = exp(1i * 2 * pi * sharedFrequencyHz * timeSeconds);
    mapShared = amplitudeMap * real(envelopeMap .* carrier);
    co2Shared = amplitudeCo2 * real(envelopeCo2 .* carrier);
end
