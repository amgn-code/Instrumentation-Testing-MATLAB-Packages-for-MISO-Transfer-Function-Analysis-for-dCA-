function [medianAbsolute, bias, scatter] = phaseRecoveryStatistics(errorsDeg)
    % phaseRecoveryStatistics Median absolute error, circular bias and centered phase IQR in degrees.
    errorsDeg = errorsDeg(isfinite(errorsDeg));
    medianAbsolute = median(abs(errorsDeg));
    [~, sampleIndex] = tfa.circularMedian(deg2rad(errorsDeg));

    if isempty(sampleIndex)
        bias = NaN;
        scatter = NaN;
    else
        bias = errorsDeg(sampleIndex);
        residualsDeg = mod(errorsDeg - bias + 180, 360) - 180;
        quartiles = tfa.percentile(residualsDeg, [25 75]);
        scatter = quartiles(2) - quartiles(1);
    end
end
