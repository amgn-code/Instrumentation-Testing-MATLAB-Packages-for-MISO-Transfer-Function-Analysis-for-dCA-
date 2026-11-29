function signals = generateSignals(simulation, target, targetCoherence, targetPhaseDeg)
    % generateSignals Construct one synthetic recording without estimating anything from it.
    % This is the walk-through of Part III as one function. The notebook calls the same steps one at a time.
    %
    % Random draws, in order (do not reorder; it fixes every realization's signals):
    %   1 placeLines: one bin per band, then a coin flip per control band
    %   2 buildIndependentTones: one start phase per line
    %   3 buildSharedLine: s, nMap, nCo2
    %   4 buildInputs: white noise for MAP, then CO2
    %   5 buildCbv: white noise for CBV
    timeSeconds = simulation.record.timeSeconds;
    keepSamples = simulation.record.keepSamples;

    % Place the lines and read their heights.
    plan = placeLines(simulation);
    plan = lineAmplitudes(plan, simulation.reference.power, simulation.reference.bandwidthHz);

    % The lines that belong to one input only, and the shared line.
    [mapIndependent, co2Independent] = buildIndependentTones(plan, timeSeconds);
    sharedIndex = find(plan.Type == "shared");
    [mapShared, co2Shared] = tfasim.buildSharedLine(plan.FrequencyHz(sharedIndex), ...
        plan.AmplitudeMap(sharedIndex), plan.AmplitudeCo2(sharedIndex), ...
        targetCoherence, targetPhaseDeg, timeSeconds, simulation.fs, simulation.sharedLine.bandwidthHz);

    % The inputs, then CBV through the known transfer functions.
    [mapSignal, co2Signal] = tfasim.buildInputs(mapIndependent, co2Independent, mapShared, co2Shared, ...
        simulation.noise.inputSnrDb);
    [cbvNoNoise, cbvNoise] = tfasim.buildCbv(mapSignal, co2Signal, ...
        target.mapCbv.complexFunction, target.co2Cbv.complexFunction, ...
        simulation.fs, keepSamples, simulation.noise.cbvSnrDb);

    % Trim the padding from the inputs. CBV was trimmed inside buildCbv.
    signals.map = mapSignal(keepSamples);
    signals.co2 = co2Signal(keepSamples);
    signals.cbv = cbvNoNoise + cbvNoise;
    signals.plan = plan;
    signals.cbvNoNoise = cbvNoNoise;
    signals.cbvNoise = cbvNoise;
end
