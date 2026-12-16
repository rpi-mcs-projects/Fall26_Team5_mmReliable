# Fall26_Team5_mmReliable
ECSE 4560 Final Project
Author: Yuxuan Chen
Team: 5

# Project overview
This Project reprdouces figure 11 from the paper "Two beams are better than one: towards reliable and high Throughput mmWave links."
The goal is to study how the phase and amplitude

# software requirements
MATLAB R2026a
mmReliable code

# Simulation parameters
- Number of antennas: 8
- Antenna spacing: Half wavelength
- Path angles: 0 and 30 degrees
- Second path strength: -3 dB
- Second path phase: +40 degrees
- Total transmit power: 1
- Phase step: 5 degrees
- Amplitude step: 1 dB

# REsults
- Optimal phase: -40 degrees
- Optimal amplitude: -3 dB
- Maximum SNR gain: 1.76 dB

# How to Run
1. Download the original source code from:
   https://github.com/ucsdwcsng/mmReliable
2. Copy the lib folder from the original repository
   into the same directory as mmReliable_code.m.
3. Open mmReliable_code.m in MATLAB.
4. Click Run to execute the entire script.

# Runtime
approximately 1-2 mins

# Data
all data are through simulation.

# code 
The original figure 11 code was provided by the authors. Additional code was added for the sigle antenna comparison, phase and amplitude analysis, and saving simulation results.

# Reference
Jain et al., "Two Beams Are Better Than One:
Towards Reliable and High Throughput mmWave Links,"
ACM SIGCOMM 2021.

Original source code:
https://github.com/ucsdwcsng/mmReliable
