# Edit the list of subjects

$subjects = "sub-010005", "sub-010010", "sub-010015", "sub-010016", "sub-010017", "sub-010019", "sub-010020", "sub-010022", "sub-010024", "sub-010027", "sub-010029", "sub-010030", "sub-010031", "sub-010032", "sub-010033", "sub-010034", "sub-010040", "sub-010056", "sub-010062", "sub-010066", "sub-010069", "sub-010070", "sub-010072", "sub-010074", "sub-010076", "sub-010077", "sub-010084", "sub-010100", "sub-010126", "sub-010136", "sub-010137", "sub-010163", "sub-010168", "sub-010183", "sub-010191", "sub-010192", "sub-010197", "sub-010201", "sub-010202", "sub-010203", "sub-010207", "sub-010213", "sub-010214", "sub-010218", "sub-010220", "sub-010224", "sub-010226", "sub-010228", "sub-010229", "sub-010253", "sub-010256", "sub-010269", "sub-010270", "sub-010304", "sub-010310", "sub-010313", "sub-010316", "sub-010318", "sub-010321"

# Edit prepropart, up to 8
$prepropart = 8 

# The script goes on from here

if ($prepropart -eq 1) {
	foreach ($sub in $subjects) {
		cd $sub
		
		#converting dwi data to mrtrix format
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrconvert -fslgrad /dwi_data/${sub}_ses-01_dwi.bvec /dwi_data/${sub}_ses-01_dwi.bval /dwi_data/${sub}_ses-01_dwi.nii.gz /dwi_data/${sub}_dwi_raw_00.mif

		#denoising
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 dwidenoise /dwi_data/${sub}_dwi_raw_00.mif /dwi_data/${sub}_dwi_denoised_01.mif

		#unringing
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrdegibbs /dwi_data/${sub}_dwi_denoised_01.mif /dwi_data/${sub}_dwi_unringed_02.mif

		#topup + eddy currents
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 dwiextract /dwi_data/${sub}_dwi_unringed_02.mif /fmap_data/${sub}_b0_AP.mif --bzero

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrmath /fmap_data/${sub}_b0_AP.mif mean /fmap_data/${sub}_mean_b0_AP.mif -axis 3

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrmath /fmap_data/${sub}_ses-01_acq-SEfmapDWI_dir-PA_epi.nii.gz mean /fmap_data/${sub}_mean_b0_PA.mif -axis 3

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrcat /fmap_data/${sub}_mean_b0_AP.mif /fmap_data/${sub}_mean_b0_PA.mif /fmap_data/${sub}_b0_pair.mif -axis 3

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 dwifslpreproc /dwi_data/${sub}_dwi_unringed_02.mif /dwi_data/${sub}_dwi_fsl_03.mif -pe_dir AP -rpe_pair -se_epi /fmap_data/${sub}_b0_pair.mif -readout_time 0.04914 -eddy_options " --repol --ol_type=mb"

		rm ./dwi/${sub}_dwi_denoised_01.mif
		rm ./dwi/${sub}_dwi_unringed_02.mif
		rm ./fmap/${sub}_b0_AP.mif
		rm ./fmap/${sub}_mean_b0_AP.mif
		rm ./fmap/${sub}_mean_b0_PA.mif

		cd ../
	}

	echo "CHECK FIELDMAP CORRECTION VISUALLY"

} elseif ($prepropart -eq 2) {
	foreach ($sub in $subjects) {
		cd $sub
		
		#bias field correction
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 dwibiascorrect ants /dwi_data/${sub}_dwi_fsl_03.mif /dwi_data/${sub}_dwi_bias_04.mif

		#brainmask creation
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 dwi2mask /dwi_data/${sub}_dwi_bias_04.mif /dwi_data/${sub}_dwi_brainmask_04.mif

		rm ./dwi/${sub}_dwi_fsl_03.mif
		
		cd ../
		
	}
	
	echo "CHECK BRAINMASK VISUALLY"
	
} elseif ($prepropart -eq 3) {
	foreach ($sub in $subjects) {
		cd $sub
		
		#response function estimation using dhollander algorithm
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 dwi2response dhollander /dwi_data/${sub}_dwi_bias_04.mif /dwi_data/${sub}_wm_rf.txt /dwi_data/${sub}_gm_rf.txt /dwi_data/${sub}_csf_rf.txt -mask /dwi_data/${sub}_dwi_brainmask_04.mif

		#single shell 3 tissue constrained spherical deconvolution (SS3T-CSD)
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" kaitj/mrtrix3tissue:v5.2.9 ss3t_csd_beta1 /dwi_data/${sub}_dwi_bias_04.mif /dwi_data/${sub}_wm_rf.txt /dwi_data/${sub}_wm_fod_05.mif /dwi_data/${sub}_gm_rf.txt /dwi_data/${sub}_gm_fod_05.mif /dwi_data/${sub}_csf_rf.txt /dwi_data/${sub}_csf_fod_05.mif -mask /dwi_data/${sub}_dwi_brainmask_04.mif
		
		cd ../
	}
	
	echo "CHECK CROSSING FIBERS ORIENTATION"
	
} elseif ($prepropart -eq 4) {
	foreach ($sub in $subjects) {
		cd $sub
		
		#Intensity normalisation
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mtnormalise /dwi_data/${sub}_wm_fod_05.mif /dwi_data/${sub}_wm_fod_norm_06.mif /dwi_data/${sub}_gm_fod_05.mif /dwi_data/${sub}_gm_fod_norm_06.mif /dwi_data/${sub}_csf_fod_05.mif /dwi_data/${sub}_csf_fod_norm_06.mif  -mask /dwi_data/${sub}_dwi_brainmask_04.mif

		#Tissue segmentation for anatomically constrained tractography
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 5ttgen fsl /anat_data/${sub}_T1w_SS_linear_anat2dti.nii -premasked /anat_data/${sub}_5tt_native.mif

		rm ./dwi/${sub}_wm_fod_05.mif
		rm ./dwi/${sub}_gm_fod_05.mif
		rm ./dwi/${sub}_csf_fod_05.mif
		
		cd ../
	}
	
	echo "CHECK VISUALLY THE 5 TISSUE IMAGES"
	
} elseif ($prepropart -eq 5) {
	foreach ($sub in $subjects) {
		cd $sub
		
		#Coregistering 5TT to DWI image
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 dwiextract -bzero /dwi_data/${sub}_dwi_bias_04.mif /dwi_data/${sub}_dwi_b0s.mif 

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrmath /dwi_data/${sub}_dwi_b0s.mif mean /dwi_data/${sub}_dwi_mean_b0.mif -axis 3

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrconvert /dwi_data/${sub}_dwi_mean_b0.mif /dwi_data/${sub}_dwi_mean_b0.nii.gz

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 flirt -in /anat_data/${sub}_T1w_SS_linear_anat2dti.nii.gz -ref /dwi_data/${sub}_dwi_mean_b0.nii.gz -interp nearestneighbour -dof 6 -noresample -omat /anat_data/${sub}_struct2diff_fsl.mat

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 transformconvert /anat_data/${sub}_struct2diff_fsl.mat /anat_data/${sub}_T1w_SS_linear_anat2dti.nii /dwi_data/${sub}_dwi_mean_b0.nii.gz flirt_import /anat_data/${sub}_struct2diff_mrtrix.txt

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 mrtransform /anat_data/${sub}_5tt_native.mif -linear /anat_data/${sub}_struct2diff_mrtrix.txt /anat_data/${sub}_5tt_coreg.mif
				
		cd ../
	}
	
	echo "CHECK THE COREGISTRATION OF 5 TISSUE IMAGE AND DWI DATA. THE COMMAND FOR THAT CAN BE FOUND IN THE SCRIPT"
	#Exemplary line: mrview ./${sub}/dwi/${sub}_dwi_bias_04.mif -overlay.load ./${sub}/anat/${sub}_5tt_coreg.mif -overlay.colourmap 1
	
} elseif ($prepropart -eq 6) {
	foreach ($sub in $subjects) {
		cd $sub
		
		rm ./dwi/${sub}_dwi_b0s.mif
		rm ./dwi/${sub}_dwi_mean_b0.mif
		rm ./anat/${sub}_5tt_native.mif

		# Generating GM-WM interface to serve as a seed for tractography
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 5tt2gmwmi /anat_data/${sub}_5tt_coreg.mif /anat_data/${sub}_gmwmi.mif

		# Generating and filtering streamlines with SIFT2
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 tckgen -act /anat_data/${sub}_5tt_coreg.mif -backtrack -seed_gmwmi /anat_data/${sub}_gmwmi.mif -nthreads 6 -maxlength 100 -cutoff 0.06 -select 10000000 /dwi_data/${sub}_wm_fod_norm_06.mif /dwi_data/${sub}_tracks_10M.tck

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 tcksift2 -act /anat_data/${sub}_5tt_coreg.mif -out_mu /dwi_data/${sub}_sift_mu.txt -out_coeffs /dwi_data/${sub}_sift_coeffs.txt -nthreads 6 /dwi_data/${sub}_tracks_10M.tck /dwi_data/${sub}_wm_fod_norm_06.mif /dwi_data/${sub}_sift_1M.txt

		# Generating a file with subset of streamlines for visualisation purposes
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" mrtrix3/mrtrix3 tckedit /dwi_data/${sub}_tracks_10M.tck -number 200k /dwi_data/${sub}_smallerTracks_200k.tck
		
		cd ../
	}
	
	echo "Check the streamlines visually"
	
} elseif ($prepropart -eq 7) {
	foreach ($sub in $subjects) {
		cd $sub
		
		rm ./dwi/${sub}_smallerTracks_200k.tck

		# Creating atlas for the participant
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 mrtransform /roi_data/${sub}_dwi_atlas.nii -linear /anat_data/${sub}_struct2diff_mrtrix.txt /roi_data/${sub}_dwi_atlas_coreg.mif

		# Creating the connectivity matrix
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 tck2connectome -symmetric -zero_diagonal -scale_invnodevol -tck_weights_in /dwi_data/${sub}_sift_1M.txt /dwi_data/${sub}_tracks_10M.tck /roi_data/${sub}_dwi_atlas_coreg.mif /dwi_data/${sub}_sconn.csv -out_assignment /dwi_data/${sub}_assignments.csv
		
		# Visualising specific connections
		# Exemplary line: connectome2tck –nodes 1,8 –exclusive ./dwi/${sub}_tracks_10M.tck ./dwi/${sub}_assignments.csv connection_name
		
		cd ../
	}
	
	echo "A czy mozna tancem wielbic Boga? A mozna, jak najbardziej, jeszcze jak!"

} elseif ($prepropart -eq 8) {
	foreach ($sub in $subjects) {
		cd $sub

		# Calculating tensor metrics
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 dwi2tensor -mask /dwi_data/${sub}_dwi_brainmask_04.mif /dwi_data/${sub}_dwi_bias_04.mif /dwi_data/${sub}_difussion_tensor.mif 
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 tensor2metric -mask /dwi_data/${sub}_dwi_brainmask_04.mif -adc /dwi_data/${sub}_adc.mif -fa /dwi_data/${sub}_fa.mif /dwi_data/${sub}_difussion_tensor.mif

		# Extracting connection specific ACD and FA values
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 tcksample -stat_tck mean /dwi_data/${sub}_tracks_10M.tck /dwi_data/${sub}_fa.mif /dwi_data/${sub}_mean_FA_per_streamline.csv	
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 tck2connectome -symmetric -zero_diagonal -scale_file /dwi_data/${sub}_mean_FA_per_streamline.csv -stat_edge mean /dwi_data/${sub}_tracks_10M.tck /roi_data/${sub}_dwi_atlas_coreg.mif /dwi_data/${sub}_fa_connectome.csv

		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 tcksample -stat_tck mean /dwi_data/${sub}_tracks_10M.tck /dwi_data/${sub}_adc.mif /dwi_data/${sub}_mean_ADC_per_streamline.csv	
		docker run --rm -it -v "$(pwd)/dwi:/dwi_data" -v "$(pwd)/fmap:/fmap_data" -v "$(pwd)/anat:/anat_data" -v "$(pwd)/rois:/roi_data" mrtrix3/mrtrix3 tck2connectome -symmetric -zero_diagonal -scale_file /dwi_data/${sub}_mean_ADC_per_streamline.csv -stat_edge mean /dwi_data/${sub}_tracks_10M.tck /roi_data/${sub}_dwi_atlas_coreg.mif /dwi_data/${sub}_adc_connectome.csv

		cd ../
	}
	
	echo "Finished"
	
} else {
echo "There is no such part of the preprocessing pipeline. Please check your input again."
}

