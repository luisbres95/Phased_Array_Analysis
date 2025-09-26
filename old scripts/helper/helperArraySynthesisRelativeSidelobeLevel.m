function sll = helperArraySynthesisRelativeSidelobeLevel(azpat,elpat)
% This function helperArraySynthesisRelativeSidelobeLevel is only in
% support of ArraySynthesisExample. It may be removed in a future release.

%   Copyright 2013 The MathWorks, Inc.

sllpk_az = arrayfun(@(k)findpeaks(azpat(:,k),'NPeaks',2,...
    'SortStr','descend'),1:size(azpat,2),'UniformOutput',false);
sll_az = cellfun(@(x)x(1)-x(2),sllpk_az);

sllpk_el = arrayfun(@(k)findpeaks(elpat(:,k),'NPeaks',2,...
    'SortStr','descend'),1:size(elpat,2),'UniformOutput',false);
sll_el = cellfun(@(x)x(1)-x(2),sllpk_el);

sll = min(sll_az,sll_el);