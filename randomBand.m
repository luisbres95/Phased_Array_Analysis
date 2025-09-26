function randomNumber = randomBand(lowerBound, upperBound)
    % Ensure lowerBound is less than upperBound
    if lowerBound > upperBound
        temp = lowerBound;
        lowerBound = upperBound;
        upperBound = temp;
    end
    % Generate a random number between lowerBound and upperBound
    randomNumber = lowerBound + (upperBound - lowerBound) * rand();
end
