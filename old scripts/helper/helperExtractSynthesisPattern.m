function [azpat,elpat,az,el] = helperExtractSynthesisPattern(antenna,fc,c,w)
% This function helperExtractSynthesisPattern is only in support of
% ArraySynthesisExample. It may be removed in a future release.

%   Copyright 2013-2016 The MathWorks, Inc.

az = -90:90;
el = -90:90;
if isa(antenna,'phased.internal.AbstractElement');
    
    azpat = mag2db(abs(antenna(fc,[az;zeros(1,length(az))])));
    elpat = mag2db(abs(antenna(fc,[zeros(1,length(el));el])));

else
    if nargin < 4
        w = ones(getNumElements(antenna),1);
    end
    arrayresp = phased.ArrayResponse('SensorArray',antenna,...
        'PropagationSpeed',c,'WeightsInputPort',true);
    azpat = mag2db(abs(arrayresp(fc,[az;zeros(1,length(az))],w)));
    elpat = mag2db(abs(arrayresp(fc,[zeros(1,length(el));el],w)));
end
   
azpat = azpat-max(azpat);
elpat = elpat-max(elpat);

