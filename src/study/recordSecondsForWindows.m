function recordSeconds = recordSecondsForWindows(windowSeconds, windowCount, fs, overlapFraction)
    % recordSecondsForWindows Duration needed for the specified complete Welch windows.
    windowSamples = round(windowSeconds * fs);
    overlapSamples = round(windowSamples * overlapFraction);
    recordSamples = windowSamples + (windowCount - 1) .* (windowSamples - overlapSamples);
    recordSeconds = recordSamples / fs;
end
