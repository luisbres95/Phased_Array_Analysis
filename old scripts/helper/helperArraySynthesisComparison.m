function helperArraySynthesisComparison(ha,haref,fc,c,flag)
% This function helperArraySynthesisComparison is only in support of
% ArraySynthesisExample. It may be removed in a future release.

%   Copyright 2013 The MathWorks, Inc.

if nargin < 5
    flag = '2d';
end

if ~strcmp(flag,'3d')
    
    clf
    subplot(2,1,1);
    pattern(ha,fc,-180:180,0,'PropagationSpeed',c,'Type','powerdb',...
        'CoordinateSystem','rectangular');
    hold on;
    pattern(haref,fc,-180:180,0,'PropagationSpeed',c,...
        'Type','powerdb','CoordinateSystem','rectangular');
    ylim([-40 2]);
    xlim([-90 90]);
    legend('Synthesized','Desired')

    subplot(2,1,2);
    pattern(ha,fc,0,-90:90,'PropagationSpeed',c,'Type','powerdb',...
        'CoordinateSystem','rectangular');
    hold on;
    pattern(haref,fc,0,-90:90,'PropagationSpeed',c,...
        'Type','powerdb','CoordinateSystem','rectangular');
    ylim([-40 2]);
    legend('Synthesized','Desired')

else
    
    clf
    subplot(2,2,1);
    pattern(haref,fc,'Type','powerdb');
    title('Desired Pattern');
    camva(4); 

    subplot(2,2,2);
    pattern(ha,fc,'PropagationSpeed',c,'Type','powerdb');
    title('Synthesized Pattern');
    camva(4);
    
    subplot(2,2,3);
    pos = getElementPosition(ha);
    scatter3(pos(1,:),pos(2,:),pos(3,:),14,'fill');
    axis off; view(90,0);
    title('Array Geometry');
    
    subplot(2,2,4);
    imagesc(ha.Taper);
    colorbar;
    title('Taper');
end


