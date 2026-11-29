function [mapIndependent, co2Independent] = buildIndependentTones(plan, timeSeconds)
    % buildIndependentTones The lines that belong to one input only.
    % A MAP line is a plain sinusoid added to MAP, a CO2 line one added to CO2, each with the amplitude from the
    % plan and a start phase drawn uniformly between 0 and 2*pi. Nothing is added to the other input at that
    % frequency, so the start phase has no relationship to anything in the other signal.
    %
    % Random draws: one start phase for EVERY line in plan order, including the shared line, whose phase is
    % not used here. Drawing it anyway keeps every realization's random stream as it was originally.
    mapIndependent = zeros(numel(timeSeconds), 1);
    co2Independent = zeros(numel(timeSeconds), 1);

    for lineIndex = 1:height(plan)
        frequencyOfLineHz = plan.FrequencyHz(lineIndex);
        startPhase = 2 * pi * rand;

        if plan.Type(lineIndex) == "MAP"
            mapIndependent = mapIndependent ...
                + plan.AmplitudeMap(lineIndex) * cos(2 * pi * frequencyOfLineHz * timeSeconds + startPhase);
        elseif plan.Type(lineIndex) == "CO2"
            co2Independent = co2Independent ...
                + plan.AmplitudeCo2(lineIndex) * cos(2 * pi * frequencyOfLineHz * timeSeconds + startPhase);
        end
    end
end
