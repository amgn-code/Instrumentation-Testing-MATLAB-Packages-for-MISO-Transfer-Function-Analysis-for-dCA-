function coherences = outputCoherences(spectra, diagonalEpsilon, responses)
    % outputCoherences Ordinary, partial and multiple coherence of the two inputs with CBV.
    % Cross-spectra use conj(input FFT) .* output FFT, as in welchSpectra and fitMiso.
    % Returns column vectors over every row of the spectra:
    %   ordinaryMap, ordinaryCo2, partialMap, partialCo2, multiple.
    Smm = real(spectra.mapPower);
    Scc = real(spectra.co2Power);
    Syy = real(spectra.cbvPower);
    Smc = spectra.mapCo2;
    Smy = spectra.mapCbv;
    Scy = spectra.co2Cbv;

    coherences.ordinaryMap = abs(Smy).^2 ./ max(Smm .* Syy, diagonalEpsilon);
    coherences.ordinaryCo2 = abs(Scy).^2 ./ max(Scc .* Syy, diagonalEpsilon);

    % Partial coherence: remove the other input from both signals.
    % S_ab.z = S_ab - S_az * S_zb / S_zz
    SmyGivenC = Smy - Smc .* Scy ./ max(Scc, diagonalEpsilon);
    SmmGivenC = Smm - abs(Smc).^2 ./ max(Scc, diagonalEpsilon);
    SyyGivenC = Syy - abs(Scy).^2 ./ max(Scc, diagonalEpsilon);
    coherences.partialMap = abs(SmyGivenC).^2 ./ max(SmmGivenC .* SyyGivenC, diagonalEpsilon);

    ScyGivenM = Scy - conj(Smc) .* Smy ./ max(Smm, diagonalEpsilon);
    SccGivenM = Scc - abs(Smc).^2 ./ max(Smm, diagonalEpsilon);
    SyyGivenM = Syy - abs(Smy).^2 ./ max(Smm, diagonalEpsilon);
    coherences.partialCo2 = abs(ScyGivenM).^2 ./ max(SccGivenM .* SyyGivenM, diagonalEpsilon);

    % Multiple coherence: power explained by the MISO model over output power.
    if nargin < 3
        responses = tfa.fitMiso(spectra, diagonalEpsilon);
    end
    explained = real(conj(responses(:, 1)) .* Smy + conj(responses(:, 2)) .* Scy);
    coherences.multiple = explained ./ max(Syy, diagonalEpsilon);
end
