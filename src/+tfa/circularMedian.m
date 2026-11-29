function [center, sampleIndex] = circularMedian(angles)
    % circularMedian Sample angle (radians) that minimizes the sum of
    % absolute circular distances to all finite input angles.
    % sampleIndex identifies the first minimizing sample in the original input.
    finiteIndices = find(isfinite(angles));
    angles = angles(finiteIndices);

    if isempty(angles)
        center = NaN;
        sampleIndex = [];
        return
    end

    distanceSums = zeros(numel(angles), 1);
    for candidate = 1:numel(angles)
        distances = abs(angle(exp(1i * (angles - angles(candidate)))));
        distanceSums(candidate) = sum(distances);
    end

    [~, best] = min(distanceSums);
    center = angles(best);
    sampleIndex = finiteIndices(best);
end
