[![HSF Training Center](https://img.shields.io/badge/HSF%20Training%20Center-browse-ff69b4)](https://hepsoftwarefoundation.org/training/curriculum.html)
[![HSF CMS Analysis Test](https://github.com/hsf-training/hsf-training-cms-analysis/actions/workflows/test-analysis.yml/badge.svg)](https://github.com/hsf-training/hsf-training-cms-analysis/actions/workflows/test-analysis.yml)
# Example analysis for the analysis preservation bootcamp

The example is an educational version of a Higgs to two tau lepton analysis based on NanoAOD-like samples from the CERN Open Data portal. To fit the computational effort of the analysis in the scope of the workshop, the samples are reduced beforehand. See the documentation below for the single steps.

Features:
- The analysis has the common steps of skimming, histogramming and plotting/fitting
- The skimming and histogramming workflow is parallelized on file basis and all results are just merged for the plotting or fitting.
- No experiment specific software needed, no experiment policies attached to the data or code.
- Minimal software dependencies (ROOT and Python), running on all major CERN infrastructure (lxplus, SWAN, all CVMFS enabled machines)
- The analysis workflow is scripted in bash so we can transfer this during the workshop to any workflow management software such as ReANA.

## Links

* [Supplementary webpage with documentation and exercises](https://hsf-training.github.io/hsf-training-cms-analysis-webpage/)
* [Indico agenda of the event](https://indico.cern.ch/event/854880/)
* [Record on the CERN Open Data portal used as baseline](https://opendata.cern.ch/record/12350)

## How to run the analysis

The analysis needs only a recent ROOT 6 release (tested with ROOT 6.38–6.40) and Python 3.

### Option 1: lxplus or any machine with CVMFS

You can run on any CVMFS-enabled machine such as lxplus by sourcing a current LCG release (select the platform matching your OS if you are not on Enterprise Linux 9). Run the following commands to connect to lxplus with your CERN account and source the software stack:

```bash
ssh your_user@lxplus.cern.ch
source /cvmfs/sft.cern.ch/lcg/views/LCG_109/x86_64-el9-gcc13-opt/setup.sh
```

### Option 2: Using conda

Install ROOT from `conda-forge` using `conda` or `mamba` (works on Linux and macOS; see the [ROOT installation guide](https://root.cern/install/#conda) for details):

```bash
conda create -n cms-analysis -c conda-forge root
conda activate cms-analysis
```

### Option 3: Using Docker

```bash
cd /path/to/analysis/repo
docker run -it --rm -v $PWD:/analysis -w /analysis rootproject/root:6.38.00-ubuntu25.10 /bin/bash
```

## Preprocessing: Reducing the initial samples

To reduce the initial samples to a fraction of the size, call the bash script `reduce.sh`, which processes all relevant samples with a constant reduction factor.

The already reduced samples are placed on a public EOS space (`root://eospublic.cern.ch//eos/root-eos/HiggsTauTauReduced/`) and are also accessible over HTTPS at `https://root.cern/files/HiggsTauTauReduced/`.

## Runtime

**Details:**
- [Data] Locally on an SSD, 6.5GB, 10% of the original samples, represents data and simulation of about 1.1fb-1 of the data taken in 2012 with CMS

- [System] Consumer laptop, single core, on reduced initial samples, everything fully sequentially

**Runtime:**
- [Skimming] 2m30s (local files as described above), 6m (streamed via XRootD)
- [Histograms] 40s
- [Plotting] Instant
- [Fit] Almost instant

Note that skimming and histogram production can also be run in multi-threading mode (via `ROOT::EnableImplicitMT()`), which scales the runtime down with the number of available cores; it is disabled by default for compatibility with single-core container and workflow environments (such as REANA).

## Step 1: Skimming

The first analysis step skims the NanoAOD-like samples with a baseline selection and finds valid muon-tau pairs. The output is written as a flat ntuple for further processing. Run `bash skim.sh /path/to/dir/with/samples /path/to/output/dir` to skim all (reduced) samples.

You have the option to download the samples beforehand or stream the data. To download the samples, run `bash download.sh /path/to/output/dir` and point the `skim.sh` script to this directory. To stream the data over HTTPS, run `bash skim.sh https://root.cern/files/HiggsTauTauReduced/ /path/to/output/dir` (or via XRootD if available, using `root://eospublic.cern.ch//eos/root-eos/HiggsTauTauReduced/`).

## Step 2: Histograms

Next, we make histograms of all variables and physics processes for later plotting. Call `bash histograms.sh /path/to/dir/with/skims /path/to/output/dir` to run the workflow.

## Step 3: Plotting

Finally, we make the physics results by combining the histograms. Run `bash plot.sh /path/to/histograms.root /path/to/output/dir` for this step.

The resulting plots are added to this repository as reference, e.g., see here the visible mass of the di-tau system:

![](plots/m_vis.png)

## Step 4: Fit
Optionally, we can fit the cross-section of any process using the histograms also used for plotting. In the implemented example, we use the HistFactory of ROOT to fit the signal strength of the Z to two tau lepton process. Call `bash fit.sh /path/to/histograms.root /path/to/output/dir` to produce the following profile:

![](plots/fit.png)
