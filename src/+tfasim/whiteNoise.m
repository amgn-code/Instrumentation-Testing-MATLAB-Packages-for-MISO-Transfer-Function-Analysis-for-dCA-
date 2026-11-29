function noise = whiteNoise(signal, snrDb)
    % whiteNoise White Gaussian noise whose power is snrDb below the power of the signal.
    noise = sqrt(var(signal) / 10^(snrDb / 10)) * randn(size(signal));
end
