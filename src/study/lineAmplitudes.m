function plan = lineAmplitudes(plan, referencePower, referenceBandwidthHz)
    % lineAmplitudes Set each line's height from the NC median power spectra.
    % At the line's frequency, read the median MAP and CO2 power spectral density and turn it into an
    % amplitude (see tfasim.toneAmplitude). Adds the columns AmplitudeMap and AmplitudeCo2 to the plan.
    % referencePower has one row per frequency bin and the columns MAP, CO2, CBV.
    plan.AmplitudeMap = zeros(height(plan), 1);
    plan.AmplitudeCo2 = zeros(height(plan), 1);

    for lineIndex = 1:height(plan)
        binRow = plan.Bin(lineIndex) + 1;    % Row in the spectrum; bin k = 0 is DC

        plan.AmplitudeMap(lineIndex) = tfasim.toneAmplitude(referencePower(binRow, 1), referenceBandwidthHz);
        plan.AmplitudeCo2(lineIndex) = tfasim.toneAmplitude(referencePower(binRow, 2), referenceBandwidthHz);
    end
end
