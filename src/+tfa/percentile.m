function result = percentile(data, percentages, dimension)
    % percentile Percentiles along one dimension, ignoring NaN.
    % Same plotting positions as prctile: (i - 0.5) / n, linear between them.
    arguments
        data double
        percentages (1,:) double
        dimension (1,1) double = NaN
    end

    if isnan(dimension)
        dimension = find(size(data) ~= 1, 1);
        if isempty(dimension)
            dimension = 1;
        end
    end

    if dimension == 2
        result = tfa.percentile(data.', percentages, 1).';
        return
    end

    columnCount = size(data, 2);
    result = NaN(numel(percentages), columnCount);

    for column = 1:columnCount
        values = sort(data(isfinite(data(:, column)), column));
        count = numel(values);

        if count == 1
            result(:, column) = values;
        elseif count > 1
            positions = ((1:count).' - 0.5) / count * 100;
            result(:, column) = interp1(positions, values, percentages(:), "linear");
            result(percentages(:) < positions(1), column) = values(1);
            result(percentages(:) > positions(end), column) = values(end);
        end
    end
end
