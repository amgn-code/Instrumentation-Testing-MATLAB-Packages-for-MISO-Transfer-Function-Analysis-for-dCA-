function [summary, groupIndex] = summarizeGroups(data, groupNames, valueNames, statistics)
    % summarizeGroups One row per group, one column per value and statistic.
    % statistics is a struct of function handles. Each handle takes the values of
    % one group (a column) and returns a scalar. Columns are named <Value>_<statistic>.
    arguments
        data table
        groupNames (1,:) string
        valueNames (1,:) string
        statistics (1,1) struct
    end

    [groupIndex, summary] = findgroups(data(:, groupNames));
    statisticNames = string(fieldnames(statistics));

    for valueName = valueNames
        for statisticName = statisticNames.'
            columnName = char(valueName + "_" + statisticName);
            summary.(columnName) = splitapply( ...
                statistics.(char(statisticName)), data.(char(valueName)), groupIndex);
        end
    end

    summary.GroupCount = accumarray(groupIndex, 1);
end
