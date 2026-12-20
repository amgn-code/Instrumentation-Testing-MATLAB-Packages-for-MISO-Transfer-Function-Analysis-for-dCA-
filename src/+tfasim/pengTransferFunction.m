function response = pengTransferFunction(frequencyHz, pathway, parameters)
    % pengTransferFunction Evaluate Peng et al. A.22 or A.29 (% CBv/mmHg).
    % The optional co2Reduced pathway omits the printed additive unity in A.29
    % for a comparison with the direct reduced circuit linearization.
    arguments
        frequencyHz double
        pathway (1,1) string {mustBeMember(pathway, ["mapCbv", "co2Cbv", "co2Reduced"])}
        parameters (1,1) struct
    end

    s = 2i * pi * frequencyHz;
    alpha1 = parameters.alpha1;
    alpha2 = parameters.alpha2;
    beta1 = parameters.beta1;
    arterialTime = s * alpha1 * parameters.tauArterial;
    autoregulationFeedback = alpha2 ./ (1 + s * parameters.tauFlow);

    denominator = alpha1 + 2 * beta1 - 1 + (1 - beta1) * arterialTime ...
        + autoregulationFeedback .* (2 - arterialTime);

    if pathway == "mapCbv"
        % A.22 uses a pressure perturbation normalized by the resting pressure drop.
        pressureNumerator = (1 - beta1) * (1 - alpha1) - 2 * autoregulationFeedback;
        normalizedResponse = (1 + pressureNumerator ./ denominator) / beta1;
        response = normalizedResponse * (100 / parameters.pressureDropMmHg);
    else
        % Printed A.29 uses a CO2 perturbation normalized by resting arterial CO2.
        co2Numerator = alpha2 * (2 * beta1 + (1 - beta1) * arterialTime);
        co2Term = co2Numerator ./ denominator;
        if pathway == "co2Cbv"
            co2Term = 1 + co2Term;
        end
        normalizedResponse = co2Term / beta1 .* parameters.co2ToFlowGainRatio ...
            ./ (1 + s * parameters.tauCo2);
        response = normalizedResponse * (100 / parameters.baselineCo2MmHg);
    end
end
