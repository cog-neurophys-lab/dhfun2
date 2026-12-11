function tests = test_td
%TEST_TD Test suite for TD01 trial descriptor write/read functionality
%
%   This test suite validates the creation, writing and reading of TD01
%   datasets in DAQ-HDF5 files according to the specification.
%
%   Run with: runtests('test_td')
%
% See also: dh.createtd, dh.writetd, dh.readtd, dh.gettdsize

tests = functiontests(localfunctions);
end

function setupOnce(testCase)
addpath('..');
testCase.TestData.DH = dh.constants();
end

function setup(testCase)
testCase.TestData.testFile = sprintf('test_td_temp_%d.dh5', randi(1000000));
if isfile(testCase.TestData.testFile)
    delete(testCase.TestData.testFile);
end
dh.createfile(testCase.TestData.testFile);
end

function teardown(testCase)
if isfield(testCase.TestData, 'testFile') && isfile(testCase.TestData.testFile)
    delete(testCase.TestData.testFile);
end
end

function [time, trialno, stimno, res1, res2] = exampleRecords(n)
time = int64((1:n)' * 2500000000);      % one trial every 2.5 s, in ns
trialno = int32((11:10+n)');
stimno = int32(mod((0:n-1)', 12) + 1);
res1 = uint32((0:n-1)');
res2 = uint32(4294967295 - (0:n-1)');  % uint32 values above intmax('int32')
end

%% Create
function testCreateTD(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;

dhfun(DH.CREATETD, filename, 100);

verifyEqual(testCase, dhfun(DH.GETTDSIZE, filename), 100);
[time, trialno, stimno, res1, res2] = dhfun(DH.READTD, filename);
verifyEqual(testCase, time, zeros(100, 1), 'New TD01 should contain zeros');
verifyEqual(testCase, trialno, zeros(100, 1, 'int32'));
verifyEqual(testCase, stimno, zeros(100, 1, 'int32'));
verifyEqual(testCase, res1, zeros(100, 1, 'uint32'));
verifyEqual(testCase, res2, zeros(100, 1, 'uint32'));
end

function testCreateTDLayoutMatchesSpec(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;

dhfun(DH.CREATETD, filename, 3);

info = h5info(filename, '/TD01');
verifyEqual(testCase, info.Datatype.Class, 'H5T_COMPOUND');
verifyEqual(testCase, info.Datatype.Size, 24);
members = info.Datatype.Type.Member;
verifyEqual(testCase, {members.Name}, {'time', 'TrialNo', 'StimNo', 'reserved1', 'reserved2'});
verifyEqual(testCase, {members(1).Datatype.Type, members(2).Datatype.Type, members(3).Datatype.Type, ...
    members(4).Datatype.Type, members(5).Datatype.Type}, ...
    {'H5T_STD_I64LE', 'H5T_STD_I32LE', 'H5T_STD_I32LE', 'H5T_STD_U32LE', 'H5T_STD_U32LE'});
end

function testCreateTDTwiceFails(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;

dhfun(DH.CREATETD, filename, 10);

verifyError(testCase, @() dhfun(DH.CREATETD, filename, 20), 'dhfun2:dh:createtd:AlreadyExists');
verifyEqual(testCase, dhfun(DH.GETTDSIZE, filename), 10, 'Existing TD01 must be preserved');
end

function testCreateTDWithFid(testCase)
% The legacy API (used by mcd2daqhdf) passes a file identifier
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;

fid = dhfun(DH.OPEN, filename, 'r+');
cleanup = onCleanup(@() dhfun(DH.CLOSE, fid));
dhfun(DH.CREATETD, fid, 7);

verifyEqual(testCase, dhfun(DH.GETTDSIZE, fid), 7);
end

%% Write and read
function testWriteReadFullTD(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;
n = 50;
[time, trialno, stimno, res1, res2] = exampleRecords(n);

dhfun(DH.CREATETD, filename, n);
fid = dhfun(DH.OPEN, filename, 'r+');
cleanup = onCleanup(@() dhfun(DH.CLOSE, fid));
dhfun(DH.WRITETD, fid, 1, n, time, trialno, stimno, res1, res2);

[time_r, trialno_r, stimno_r, res1_r, res2_r] = dhfun(DH.READTD, fid, 1, n);
verifyEqual(testCase, time_r, double(time));
verifyEqual(testCase, trialno_r, trialno);
verifyEqual(testCase, stimno_r, stimno);
verifyEqual(testCase, res1_r, res1);
verifyEqual(testCase, res2_r, res2);

% Reading without a range returns all records
[time_all, trialno_all] = dhfun(DH.READTD, fid);
verifyEqual(testCase, time_all, double(time));
verifyEqual(testCase, trialno_all, trialno);
end

function testWriteReadPartialTD(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;
n = 100;
[time, trialno, stimno, res1, res2] = exampleRecords(n);

dhfun(DH.CREATETD, filename, n);
fid = dhfun(DH.OPEN, filename, 'r+');
cleanup = onCleanup(@() dhfun(DH.CLOSE, fid));
batches = [1 30; 31 70; 71 100];
for b = 1:size(batches, 1)
    r = batches(b, 1):batches(b, 2);
    dhfun(DH.WRITETD, fid, r(1), r(end), time(r), trialno(r), stimno(r), res1(r), res2(r));
end

for b = 1:size(batches, 1)
    r = batches(b, 1):batches(b, 2);
    [time_r, trialno_r, stimno_r, res1_r, res2_r] = dhfun(DH.READTD, fid, r(1), r(end));
    verifyEqual(testCase, time_r, double(time(r)));
    verifyEqual(testCase, trialno_r, trialno(r));
    verifyEqual(testCase, stimno_r, stimno(r));
    verifyEqual(testCase, res1_r, res1(r));
    verifyEqual(testCase, res2_r, res2(r));
end
end

function testWriteTDOutputTypes(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;
[time, trialno, stimno, res1, res2] = exampleRecords(5);

dhfun(DH.CREATETD, filename, 5);
dhfun(DH.WRITETD, filename, 1, 5, time, trialno, stimno, res1, res2);

[time_r, trialno_r, stimno_r, res1_r, res2_r] = dhfun(DH.READTD, filename);
verifyClass(testCase, time_r, 'double');
verifyClass(testCase, trialno_r, 'int32');
verifyClass(testCase, stimno_r, 'int32');
verifyClass(testCase, res1_r, 'uint32');
verifyClass(testCase, res2_r, 'uint32');
verifySize(testCase, time_r, [5 1]);
end

function testWriteTDReservedDefaultToZero(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;
[time, trialno, stimno] = exampleRecords(5);

dhfun(DH.CREATETD, filename, 5);
dhfun(DH.WRITETD, filename, 1, 5, time, trialno, stimno);

[~, trialno_r, ~, res1_r, res2_r] = dhfun(DH.READTD, filename);
verifyEqual(testCase, trialno_r, trialno);
verifyEqual(testCase, res1_r, zeros(5, 1, 'uint32'));
verifyEqual(testCase, res2_r, zeros(5, 1, 'uint32'));
end

function testWriteTDDoubleTimesAreRounded(testCase)
% mcd2daqhdf passes times as double nanoseconds computed from seconds
% (timeStamp/1E-9). 13.3317 s gives 13331699999.999998 ns, which the
% legacy dhfun truncated to 13331699999, while the EV02 event of the same
% sample was stored as 13331700000. Times must be rounded instead.
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;
seconds = [6.6382; 13.3317; 24.7377];
time = seconds / 1E-9;
verifyNotEqual(testCase, time, round(time), 'Test data must have non-integer ns values');

dhfun(DH.CREATETD, filename, 3);
dhfun(DH.WRITETD, filename, 1, 3, time, int32([12; 14; 16]), int32([0; 0; 0]));

time_r = dhfun(DH.READTD, filename);
verifyEqual(testCase, time_r, [6638200000; 13331700000; 24737700000]);
end

function testWriteTDLengthMismatch(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;
[time, trialno, stimno, res1, res2] = exampleRecords(10);

dhfun(DH.CREATETD, filename, 20);

verifyError(testCase, @() dhfun(DH.WRITETD, filename, 1, 11, time, trialno, stimno), ...
    'dhfun2:dh:writetd:InvalidTimeLength');
verifyError(testCase, @() dhfun(DH.WRITETD, filename, 1, 10, time, trialno(1:9), stimno), ...
    'dhfun2:dh:writetd:InvalidTrialNoLength');
verifyError(testCase, @() dhfun(DH.WRITETD, filename, 1, 10, time, trialno, stimno(1:9)), ...
    'dhfun2:dh:writetd:InvalidStimNoLength');
verifyError(testCase, @() dhfun(DH.WRITETD, filename, 1, 10, time, trialno, stimno, res1(1:9), res2), ...
    'dhfun2:dh:writetd:InvalidReserved1Length');
verifyError(testCase, @() dhfun(DH.WRITETD, filename, 1, 10, time, trialno, stimno, res1, res2(1:9)), ...
    'dhfun2:dh:writetd:InvalidReserved2Length');
end

function testWriteTDWithoutDatasetFails(testCase)
DH = testCase.TestData.DH;
filename = testCase.TestData.testFile;
[time, trialno, stimno] = exampleRecords(3);

verifyError(testCase, @() dhfun(DH.WRITETD, filename, 1, 3, time, trialno, stimno), ?MException);
end

%% Existing file
function testReadExistingTD(testCase)
% test_data.dh5 holds 385 TD01 records written by the legacy dhfun
DH = testCase.TestData.DH;
filename = 'test_data.dh5';
raw = h5read(filename, '/TD01');

verifyEqual(testCase, dhfun(DH.GETTDSIZE, filename), 385);

fid = dhfun(DH.OPEN, filename, 'r');
cleanup = onCleanup(@() dhfun(DH.CLOSE, fid));
[time, trialno, stimno, res1, res2] = dhfun(DH.READTD, fid);
verifyEqual(testCase, time, double(raw.time));
verifyEqual(testCase, trialno, raw.TrialNo);
verifyEqual(testCase, stimno, raw.StimNo);
verifyEqual(testCase, res1, raw.reserved1);
verifyEqual(testCase, res2, raw.reserved2);

[time_part, trialno_part] = dhfun(DH.READTD, fid, 101, 110);
verifyEqual(testCase, time_part, double(raw.time(101:110)));
verifyEqual(testCase, trialno_part, raw.TrialNo(101:110));
end
