function [center, lowerQuartile, upperQuartile] = circularSummary(angles)
    % circularSummary Median angle and quartiles on the branch around it (rad).
    arguments
        angles (:,1) double
    end

    center = circularMedian(angles);
    offsets = angle(exp(1i * (angles - center)));
    quartiles = prctile(offsets, [25 75], 1);
    lowerQuartile = center + quartiles(1);
    upperQuartile = center + quartiles(2);
end

function center = circularMedian(angles)
    % circularMedian Sample angle (radians) that minimizes the sum of
    % absolute circular distances to all finite input angles.
    angles = angles(isfinite(angles));

    if isempty(angles)
        center = NaN;
        return
    end

    distanceSums = zeros(numel(angles), 1);
    for candidate = 1:numel(angles)
        distances = abs(angle(exp(1i * (angles - angles(candidate)))));
        distanceSums(candidate) = sum(distances);
    end

    [~, best] = min(distanceSums);
    center = angles(best);
end
