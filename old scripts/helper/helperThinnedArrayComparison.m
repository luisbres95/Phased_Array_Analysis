function w = helperThinnedArrayComparison(ha,fc,c,w,legstr)
% This function helperThinnedArrayComparison is only in support of
% ArraySynthesisExample. It may be removed in a future release.

%   Copyright 2013 The MathWorks, Inc.

if nargin < 5
    legstr = {'Full'};
end

if nargin < 4
    w = ones(getNumElements(ha),1);
end

angspan = -90:90;

subplot(211);

pattern(ha,fc,angspan,0,'PropagationSpeed',c,...
    'Type','powerdb','Weights',w,'CoordinateSystem','rectangular');
legend(legstr);
ylim([-40 2]);

subplot(212);

pattern(ha,fc,0,angspan,'PropagationSpeed',c,...
    'Type','powerdb','Weights',w,'CoordinateSystem','rectangular');
legend(legstr);
ylim([-40 2]);



