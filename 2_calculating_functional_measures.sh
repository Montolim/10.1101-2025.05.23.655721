# This script is supposed to be run on the fMRIprep output after copying the resulting files to another folder. From the functional output we copied the preprocessed time series in MNI space and the confound files. From the anatomical one we took the brainmask in MNI space.
# Before running the script you need to use the "prep_denoising_regressors.py" script to create the regressors for denoising.
#!/bin/bash

# Edit subjects
subjects='sub-010005 sub-010010 sub-010015 sub-010016 sub-010017 sub-010019 sub-010020 sub-010022 sub-010024 sub-010027 sub-010029 sub-010030 sub-010031 sub-010032 sub-010033 sub-010034 sub-010040 sub-010056 sub-010060 sub-010062 sub-010066 sub-010069 sub-010070 sub-010072 sub-010074 sub-010076 sub-010077 sub-010083 sub-010084 sub-010100 sub-010126 sub-010136 sub-010137 sub-010150 sub-010163 sub-010168 sub-010183 sub-010191 sub-010192 sub-010197 sub-010201 sub-010202 sub-010203 sub-010207 sub-010213 sub-010214 sub-010218 sub-010220 sub-010224 sub-010226 sub-010228 sub-010229 sub-010253 sub-010256 sub-010265 sub-010269 sub-010270 sub-010304 sub-010310 sub-010313 sub-010316 sub-010318 sub-010321'

#Edit rois
rois='DR VTA L_LC L_STG0 L_STG2 R_LC R_STG0 R_STG2'

#Define the path to the folder with fMRIprep output

path='/mnt/c/Users/noradrenameme/example_path'

#Edit part
part=2
# part 1: prepro + ALFF + fALFF
# part 2: resting-state functional connectivity

## The script runs from here

if [[ ${part} == "1" ]]; then

cd ${path}

for sub in ${subjects[@]}

do

	#Entering sub directory
	cd ${sub}

	#Resampling anat brainmask to epi resolution
	3dresample -master ${sub}_ses-01_task-rest_acq-AP_run-01_space-MNI152NLin2009cAsym_desc-preproc_bold.nii.gz -prefix ${sub}_brainmask.nii -input ${sub}_ses-01_acq-mp2rage_space-MNI152NLin2009cAsym_desc-brain_mask.nii.gz

    #Calculating signal to noise ratio
    3dTstat -tsnr -mask ${sub}_brainmask.nii -prefix ${sub}_tsnr.nii ${sub}_ses-01_task-rest_acq-AP_run-01_space-MNI152NLin2009cAsym_desc-preproc_bold.nii.gz
  
	#Smoothing with a 4mm filter
	3dBlurInMask -input ${sub}_ses-01_task-rest_acq-AP_run-01_space-MNI152NLin2009cAsym_desc-preproc_bold.nii.gz -FWHM 4 -mask ${sub}_brainmask.nii -prefix ${sub}_smoothed_01.nii.gz

	# Regression and band-pass filtering for ALFF and connectivity
	3dDeconvolve -input ${sub}_smoothed_01.nii.gz -mask ${sub}_brainmask.nii -polort 0 -ortvec ${sub}_denoising_regressors.tsv baseline -x1D ${sub}_denoising_matrix_ALFF.1D -xjpeg ${sub}_denoising_matrix_ALFF.jpg -bout -bucket ${sub}_full_decon.nii
	rm ${sub}_full_decon.nii
	rm 3dDeconvolve.err
	rm ${sub}_full_decon.REML_cmd
	
	3dTproject -polort 2 -input ${sub}_smoothed_01.nii.gz -mask ${sub}_brainmask.nii -prefix ${sub}_ALFF_denoised.nii.gz -ort ${sub}_denoising_matrix_ALFF.1D -passband 0.01 0.1

	# normalised ALFF calculation
	3dRSFC -no_rs_out -nodetrend -input ${sub}_ALFF_denoised.nii.gz -mask ${sub}_brainmask.nii -band 0 99999 -prefix ${sub}

	3dcalc -a ${sub}_mALFF+tlrc.BRIK -expr 'a' -prefix ${sub}_norm_ALFF.nii
	rm *.BRIK
	rm *.HEAD
	rm *.BRIK.gz
	
	# Polynomial detrending-less regression for fALFF
	3dDeconvolve -input ${sub}_smoothed_01.nii.gz -mask ${sub}_brainmask.nii -polort 0 -ortvec ${sub}_denoising_regressors.tsv baseline -x1D ${sub}_denoising_matrix_fALFF.1D -xjpeg ${sub}_denoising_matrix_fALFF.jpg -bout -bucket ${sub}_partial_decon.nii
	rm ${sub}_partial_decon.nii
	rm 3dDeconvolve.err
	rm ${sub}_partial_decon.REML_cmd

	# fALFF calculation
	3dRSFC -no_rs_out -nodetrend -ort ${sub}_denoising_matrix_fALFF.1D -input ${sub}_smoothed_01.nii.gz -mask ${sub}_brainmask.nii -band 0.01 0.1 -prefix ${sub}

	# normalised fALFF calculation
	mean_fALFF=$(3dmaskave -mask ${sub}_brainmask.nii -quiet -mrange 1 1 ${sub}_fALFF+tlrc.BRIK)
	3dcalc -a ${sub}_fALFF+tlrc.BRIK -expr a/$mean_fALFF -prefix ${sub}_norm_fALFF.nii
	
	rm *.BRIK
	rm *.HEAD
	
	# Leaving sub directory
	cd ../

done

#Loop for extracting the calculated ALFF and fALFF values across the ROIs

for roi in ${rois[@]}

do

	for sub in ${subjects[@]}

	do

		3dmaskave -quiet -mask ${roi}_resampled.nii -mrange 1 1 ./${sub}/${sub}_norm_ALFF.nii >> ./results/${roi}_ALFF.1D
		3dmaskave -quiet -mask ${roi}_resampled.nii -mrange 1 1 ./${sub}/${sub}_norm_fALFF.nii >> ./results/${roi}_fALFF.1D

	done

done

elif [[ ${part} == "2" ]]; then

for sub in ${subjects[@]}

do
    for roi in ${rois[@]}

        do
            # Extracting time-series from ROIs
        	3dmaskave -quiet -mask ./rois/${roi}_resampled.nii -mrange 1 1 ./${path}/${sub}/${sub}_ALFF_denoised.nii.gz > ./${path}/${sub}/${sub}_${roi}_ts.1D

            # Performing seed-based correlations
        	3dTcorr1D -pearson -Fisher -mask ./${path}/${sub}/${sub}_brainmask.nii -prefix ./${path}/${sub}/${sub}_${roi}_corr.nii ./${path}/${sub}/${sub}_ALFF_denoised.nii.gz ./${path}/${sub}/${sub}_${roi}_ts.1D
    
        done


done

fi