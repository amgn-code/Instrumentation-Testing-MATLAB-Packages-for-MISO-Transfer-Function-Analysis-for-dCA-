function [scores, frequencyInfo] = lineErrors(plan, estimates, target, coherences, frequencyHz)
    % lineErrors One row per (line, pathway scored, method).
    % MAP line -> mapCbv; CO2 line -> co2Cbv; shared line -> both.
    % The estimate is read at row plan.Bin + 1. The true value comes from the target.
    scores = table();
    frequencyRows = zeros(0, 3);

    for lineIndex = 1:height(plan)
        if plan.Type(lineIndex) == "MAP"
            pathwaysScored = "mapCbv";
        elseif plan.Type(lineIndex) == "CO2"
            pathwaysScored = "co2Cbv";
        else
            pathwaysScored = ["mapCbv", "co2Cbv"];
        end

        row = plan.Bin(lineIndex) + 1;

        for pathway = pathwaysScored
            trueResponse = target.(pathway).complexFunction(plan.FrequencyHz(lineIndex));
            if pathway == "mapCbv"
                ordinaryName = "ordinaryMap";
                partialName = "partialMap";
            else
                ordinaryName = "ordinaryCo2";
                partialName = "partialCo2";
            end

            for method = ["siso", "miso"]
                estimate = estimates.(method).(pathway)(row);
                gainError = abs(estimate) / abs(trueResponse) - 1;
                phaseErrorDeg = rad2deg(angle(estimate / trueResponse));
                scores = [scores; table(plan.Band(lineIndex), plan.Type(lineIndex), ...
                    string(pathway), upper(string(method)), ...
                    abs(trueResponse), rad2deg(angle(trueResponse)), ...
                    gainError, phaseErrorDeg, ...
                    coherences.(ordinaryName)(row), coherences.(partialName)(row), ...
                    coherences.multiple(row), ...
                    VariableNames=["Band", "Type", "Pathway", "Method", "TrueGain", "TruePhaseDeg", ...
                    "GainError", "PhaseErrorDeg", ...
                    "CoherenceOrdinary", "CoherencePartial", "CoherenceMultiple"])]; %#ok<AGROW>
                frequencyRows = [frequencyRows; plan.FrequencyHz(lineIndex), frequencyHz(row), ...
                    frequencyHz(row) - plan.FrequencyHz(lineIndex)]; %#ok<AGROW>
            end
        end
    end
    frequencyInfo = array2table(frequencyRows, ...
        VariableNames=["GeneratedFrequencyHz", "AnalysisFrequencyHz", "FrequencyOffsetHz"]);
end
