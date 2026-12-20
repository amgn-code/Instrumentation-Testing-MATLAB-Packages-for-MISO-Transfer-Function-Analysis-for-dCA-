function exportBroadbandResults(results, couplingConditions, couplingSweep, settings, bandNames, resultsFolder)
    % The MAT file holds frequency-resolved summaries and the CSVs give band results.
    save(fullfile(resultsFolder, "recovery-summary.mat"), "results", "couplingConditions", "couplingSweep", "settings");
    writetable(couplingConditions, fullfile(resultsFolder, "coupling-conditions.csv"));
    writetable(couplingSweep, fullfile(resultsFolder, "coupling-grid.csv"));
    conditionCount = height(couplingConditions);
    bandCount = numel(bandNames);
    recoveryTables = cell(conditionCount * height(settings), 1);
    realizedTables = cell(conditionCount, 1);
    pathways = ["MAP"; "EtCO2"];
    methods = ["SISO"; "MISO"];
    for conditionId = 1:conditionCount
        summary = results(conditionId);
        realizedTables{conditionId} = table(repmat(conditionId, bandCount, 1), bandNames(:), ...
            summary.inputCoherence.', summary.inputCoherenceIQR(1, :).', summary.inputCoherenceIQR(2, :).', ...
            summary.inputPhaseDeg.', summary.inputPhaseIQR(1, :).', summary.inputPhaseIQR(2, :).', ...
            VariableNames=["ConditionId", "Band", "CoherenceMedian", "CoherenceQ1", "CoherenceQ3", ...
            "PhaseMedianDeg", "PhaseQ1Deg", "PhaseQ3Deg"]);
        for setting = 1:height(settings)
            [band, pathway, method] = ndgrid(1:bandCount, 1:2, 1:2);
            rows = numel(band);
            gain = summary.welchGainMAE(:, :, :, setting);
            phase = summary.welchPhaseMAE(:, :, :, setting);
            impulse = NaN(rows, 1);
            if setting == 1
                % The impulse MAE covers all retained frequencies for each pathway and method.
                mapImpulse = summary.impulseMAE;
                impulse = mapImpulse(sub2ind([2 2], pathway(:), method(:)));
            end
            tableIndex = (conditionId - 1) * height(settings) + setting;
            recoveryTables{tableIndex} = table(repmat(conditionId, rows, 1), ...
                repmat(settings.Analysis(setting), rows, 1), ...
                repmat(settings.WindowSeconds(setting), rows, 1), ...
                repmat(settings.WindowCount(setting), rows, 1), ...
                repmat(settings.RecordSeconds(setting), rows, 1), ...
                bandNames(band(:)), pathways(pathway(:)), methods(method(:)), ...
                gain(:), phase(:), impulse, ...
                VariableNames=["ConditionId", "Analysis", "WindowSeconds", "WindowCount", ...
                "RecordSeconds", "Band", "Pathway", "Method", "GainMAE", "PhaseMAEDeg", "FullBandImpulseMAE"]);
        end
    end
    writetable(vertcat(realizedTables{:}), fullfile(resultsFolder, "realized-input-coupling.csv"));
    writetable(vertcat(recoveryTables{:}), fullfile(resultsFolder, "band-recovery.csv"));
end
