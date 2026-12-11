function tests = test_trialfun_general
%TEST_TRIALFUN_GENERAL Tests for dh.trialfun_general with synthetic events
%
%   dh.trialfun_general reads neither the header nor the events when they
%   are given in cfg, so these tests run without FieldTrip.
%
%   Run with: runtests('test_trialfun_general')
%
% See also: dh.trialfun_general

tests = functiontests(localfunctions);
end

function setupOnce(testCase) %#ok<INUSD>
addpath('..');
end

% Trigger codes: 1 trial start, 3 alignment (e.g. stimulus onset), 2 trial end
function cfg = makeCfg(trialStartS, alignS, trialEndS, mapStartS, mapEndS)
fs = 1000;
times = [trialStartS(:) alignS(:) trialEndS(:)]';
values = repmat([1; 3; 2], 1, numel(trialStartS));
event = struct('type', 'trigger', 'value', num2cell(values(:)'), ...
    'sample', num2cell(round(times(:)' * fs) + 1), ...
    'offset', [], 'duration', 0, 'timestamp', num2cell(times(:)' * 1e9));

nTrials = numel(mapStartS);
cfg = struct();
cfg.hdr.Fs = fs;
cfg.hdr.trialmap = struct( ...
    'TrialNo', int32(10 + (0:nTrials-1)'), ...
    'StimNo', int32(100 + (0:nTrials-1)'), ...
    'Outcome', int32(ones(nTrials, 1)), ...
    'StartTime', int64(mapStartS(:) * 1e9), ...
    'EndTime', int64(mapEndS(:) * 1e9));
cfg.event = event;
cfg.trialdef.startTrigger = 1;
cfg.trialdef.endTrigger = 2;
cfg.trialdef.alignTrigger = 3;
end

function testSeparateTrials(testCase)
cfg = makeCfg([1 3 5], [1.5 3.5 5.5], [2 4 6], [1 3 5], [2 4 6]);

trl = dh.trialfun_general(cfg);

verifyEqual(testCase, trl(:, 4), [10; 11; 12], 'trial numbers');
verifyEqual(testCase, trl(:, 5), [100; 101; 102], 'stimulus numbers');
verifyEqual(testCase, trl(:, 1:2), [1001 2001; 3001 4001; 5001 6001], 'start and end samples');
verifyEqual(testCase, trl(:, 3), [-500; -500; -500], 'offsets');
end

function testOverlappingTrialmapWindows(testCase)
% The second trial's trialmap window (3-7 s) reaches into the third trial
% (5-6 s), so the third trial's align trigger (5.5 s) falls into both
% windows. Before the fix, find returned two indices and the assignment
% failed ("left side is 1-by-1, right side is 2-by-1"). It must be assigned
% to the trial that started last, the third.
cfg = makeCfg([1 3 5], [1.5 3.5 5.5], [2 4 6], [1 3 5], [2 7 6]);

trl = dh.trialfun_general(cfg);

verifyEqual(testCase, trl(:, 4), [10; 11; 12], 'trial numbers');
verifyEqual(testCase, trl(:, 5), [100; 101; 102], 'stimulus numbers');
end

function testOverlapOrderInTrialmapDoesNotMatter(testCase)
% Same as above with the trialmap rows of the overlapping trials swapped:
% the trial with the latest start must win, not the last row.
cfg = makeCfg([1 3 5], [1.5 3.5 5.5], [2 4 6], [1 5 3], [2 6 7]);

trl = dh.trialfun_general(cfg);

verifyEqual(testCase, trl(:, 4), [10; 12; 11], 'trial numbers');
end

function testNoMatchingTrial(testCase)
% The third align trigger (5.5 s) is in no trialmap window: warning, and the
% trial keeps zeros in columns 4-6
cfg = makeCfg([1 3 5], [1.5 3.5 5.5], [2 4 6], [1 3 8], [2 4 9]);

trl = verifyWarning(testCase, @() dh.trialfun_general(cfg), ...
    'dhfun2:trialfun_general:NoMatchingTrialFound');

verifyEqual(testCase, trl(:, 4), [10; 11; 0], 'trial numbers');
end
