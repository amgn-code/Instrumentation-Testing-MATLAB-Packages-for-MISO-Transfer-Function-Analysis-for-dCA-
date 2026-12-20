function recording = generateBroadbandRecording(simulation, target, prescribedCoherence, prescribedPhaseDeg, seed)
    % generateBroadbandRecording Return full-period MAP, EtCO2 and CBv columns.
    % The two known pathways are evaluated on the full input grids before cropping.
    arguments
        simulation (1,1) struct
        target (1,1) struct
        prescribedCoherence (1,:) double
        prescribedPhaseDeg (1,:) double
        seed (1,1) double
    end

    randomStream = RandStream("mt19937ar", Seed=seed);
    inputs = tfasim.deodatisInputs(simulation, prescribedCoherence, prescribedPhaseDeg, randomStream);
    cbvFromMap = tfasim.applyTransferFunction(inputs(:, 1), simulation.fs, target.mapCbv.complexFunction);
    cbvFromCo2 = tfasim.applyTransferFunction(inputs(:, 2), simulation.fs, target.co2Cbv.complexFunction);
    recording = [inputs, cbvFromMap + cbvFromCo2];
end
