function responses = fitMiso(spectra, diagonalEpsilon)
    % Columns are MAP-to-CBV and CO2-to-CBV. Each row is one frequency.
    frequencyCount = numel(spectra.frequencyHz);
    responses = complex(NaN(frequencyCount, 2));

    for bin = 1:frequencyCount
        inputMatrix = [
            spectra.mapPower(bin), spectra.mapCo2(bin);
            conj(spectra.mapCo2(bin)), spectra.co2Power(bin)];
        outputVector = [spectra.mapCbv(bin); spectra.co2Cbv(bin)];
        % Leave unidentified frequencies as NaN.
        if all(isfinite(inputMatrix), "all") && rcond(inputMatrix) > eps
            estimate = (inputMatrix + diagonalEpsilon*eye(2)) \ outputVector;
            responses(bin, :) = estimate.';
        end
    end
end
