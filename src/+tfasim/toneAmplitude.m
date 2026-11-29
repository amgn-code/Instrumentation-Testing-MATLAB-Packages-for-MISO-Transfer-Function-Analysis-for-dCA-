function amplitude = toneAmplitude(psdAtBin, referenceBandwidthHz)
    % toneAmplitude Nominal line amplitude from PSD times a fixed reference-bin width.
    amplitude = sqrt(2 * psdAtBin * referenceBandwidthHz);
end
