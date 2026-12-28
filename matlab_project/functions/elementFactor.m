function EF = elementFactor(f, W, Le, theta)
%ELEMENTFACTOR  Array element factor = the patch's own H-plane pattern
%   (from the analytical two-slot cavity model, patchPatternEH.m). This
%   is frequency-dependent (as a real element pattern is), which is used
%   consistently everywhere in this project rather than assuming a fixed
%   element pattern across the sweep.

    [~, FH] = patchPatternEH(f, W, Le, theta);
    EF = FH;
end
