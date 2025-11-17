#!/bin/bash

# EDIT subjects
subjects='sub-010005 sub-010010 sub-010015 sub-010016 sub-010017 sub-010019 sub-010020 sub-010022 sub-010024 sub-010027 sub-010029 sub-010030 sub-010031 sub-010032 sub-010033 sub-010034 sub-010040 sub-010056 sub-010062 sub-010066 sub-010069 sub-010070 sub-010072 sub-010074 sub-010076 sub-010077 sub-010084 sub-010100 sub-010126 sub-010136 sub-010137 sub-010163 sub-010168 sub-010183 sub-010191 sub-010192 sub-010197 sub-010201 sub-010202 sub-010203 sub-010207 sub-010213 sub-010214 sub-010218 sub-010220 sub-010224 sub-010226 sub-010228 sub-010229 sub-010253 sub-010256 sub-010269 sub-010270 sub-010304 sub-010310 sub-010313 sub-010316 sub-010318 sub-010321'

### We binarised the clusters from the functional analysis in MNI space, followed by non-linear trasnformation to the anatomical space of each participant. 
### Subcortical ROIs were delineated manually, and did not entered the analysis until the prepropart 3 (resampling)

# EDIT rois
rois='B_VMPFC L_DMPFC L_IPL_1 L_IPL_2 L_MTG_1 L_MTG_2 R_IPL R_STG'
#rois='VTA DR R_LC L_LC' 	## THESE ARE THE SUBCORTICAL ROIS


# EDIT prepropart: 1 non-linear transformation of ROIs to native space -> EDIT ROIS MANUALLY ACCORDING TO INSTRUCTION -> 2 saving edited cortical ROIs, resampling to DWI resolution, dilation of DWI ROIs -> VISUAL CHECK OF DWI ROI SIZE, CORRECT ROIS IF NEEDED 
# -> 3 repeating steps 2 for subcortical ROIs -> 4 combined mask of DWI ROIs -> CHECK OVERLAP (ANY 2 VALUES?)
prepropart="1"

#Starting directory: guilt_network
if [[ ${prepropart} == "1" ]]; then

	for sub in ${subjects[@]}
		do

		echo "${sub} linear transformation between MNI and anat --- initial matrix for warping ROIs to native space"

		mkdir ./subs/${sub}/rois

		cp ./subs/${sub}/${sub}_T1w_SS.nii ./subs/${sub}/rois/${sub}_T1w_SS.nii

		align_epi_anat.py -dset1to2 -dset1 ./rois/Template_T1.nii -dset2 ./subs/${sub}/rois/${sub}_T1w_SS.nii -dset1_strip None -dset2_strip None -suffix _linear_MNI2anat.nii -giant_move -ex_mode quiet -deoblique on -Allineate_opts -maxscl 1.6

		mv Template_T1_linear_MNI2anat.nii ./subs/${sub}/rois/${sub}_T1w_linear_MNI2anat.nii
		mv Template_T1_linear_MNI2anat.nii_mat.aff12.1D ./subs/${sub}/rois/${sub}_T1w_linear_MNI2anat.nii_mat.aff12.1D

		echo "${sub} non-linear transformation between anat-coregistered MNI and anat --- refined matrix for warping ROIs to native space"
		3dQwarp -prefix ./subs/${sub}/rois/${sub}_T1w_nonlinear_MNI2anat.nii -base ./subs/${sub}/rois/${sub}_T1w_SS.nii -source ./subs/${sub}/rois/${sub}_T1w_linear_MNI2anat.nii -blur 0 0 -patchmin 7

		echo "${sub} resampling skull-stripped T1 to MNI resolution to avoid ROI size change prior to non-linear transformation"
		3dresample -prefix ./subs/${sub}/rois/${sub}_T1w_SS_MNI_res.nii -master ./rois/L_IPL_1.nii -inset ./subs/${sub}/rois/${sub}_T1w_SS.nii

		echo "${sub} warping ROIs from MNI to native space"

		for roi in ${rois[@]}
			do
			
			3dAllineate -prefix ./subs/${sub}/rois/${sub}_${roi}_linear.nii -base ./subs/${sub}/rois/${sub}_T1w_SS_MNI_res.nii -1Dmatrix_apply ./subs/${sub}/rois/${sub}_T1w_linear_MNI2anat.nii_mat.aff12.1D -input ./rois/${roi}.nii
			3dNwarpApply -nwarp ./subs/${sub}/rois/${sub}_T1w_nonlinear_MNI2anat_WARP.nii -source ./subs/${sub}/rois/${sub}_${roi}_linear.nii -prefix ./subs/${sub}/rois/${sub}_${roi}_nonlinear.nii
			rm ./subs/${sub}/rois/${sub}_${roi}_linear.nii	
	
			done
			
		rm ./subs/${sub}/rois/${sub}_T1w_linear_MNI2anat.nii
		
		done
		
echo "PLEASE MANUALLY CHECK, CLUSTERISE, MASK AND NAME LEFT/RIGHT ROIs IN CONVENTION ${sub}_L/R_ROIname_anat --- instructions in the script file!"

### INSTRUCTIONS FOR ROI EDITING ###
#1 Please open AFNI and put the ROIs in the overlay. Clusterize with NN level = 3 and minimal voxel extent = 2.
#2 Adjust the threshold to such a level that ROI has the same size as originally in the MNI space.
#3 Save each ROI to a separate dataset using WRITE option IN THE SAME ORDER they appear in the dropown menu.

elif [[ ${prepropart} == "2" ]]; then

for sub in ${subjects[@]}
	do	
	
#	echo 'Creating binary masks of ROIs in native space for ${sub}'
	3dcalc -a ./subs/${sub}/rois/Clust1_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_B_VMPFC_anat.nii
	3dcalc -a ./subs/${sub}/rois/Clust2_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_L_DMPFC_anat.nii	
	3dcalc -a ./subs/${sub}/rois/Clust3_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_L_IPL_1_anat.nii
	3dcalc -a ./subs/${sub}/rois/Clust4_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_L_IPL_2_anat.nii
	3dcalc -a ./subs/${sub}/rois/Clust5_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_L_MTG_1_anat.nii
	3dcalc -a ./subs/${sub}/rois/Clust6_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_L_MTG_2_anat.nii
	3dcalc -a ./subs/${sub}/rois/Clust7_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_R_IPL_anat.nii
	3dcalc -a ./subs/${sub}/rois/Clust8_mask_0001+orig.BRIK.gz -expr 'ispositive(a)' -prefix ./subs/${sub}/rois/${sub}_R_STG_anat.nii
	
	rm ./subs/${sub}/rois/Clust*
	rm ./subs/${sub}/rois/${sub}_T1w_SS_MNI_res.nii
	
	echo "Resampling ROIs to DWI resolution, dilation of DWI ROIs for ${sub}"

# Corregistering anat to DWI

	align_epi_anat.py -dset2to1 -dset1 ./subs/${sub}/${sub}_ses-01_dwi_unwarped_single_volume_02.nii -dset2 ./subs/${sub}/${sub}_T1w_SS.nii -dset1_strip None -dset2_strip None -suffix _linear_anat2dti.nii  -giant_move -ex_mode quiet -deoblique on -Allineate_opts -maxscl 1.6 -cost lpc

	rm ${sub}_ses-01_dwi_unwarped_single_volume_02_linear_anat2dti.nii_e2a_only_mat.aff12.1D
	rm ${sub}_T1w_SS_linear_anat2dti.nii
	mv ${sub}_T1w_SS_linear_anat2dti.nii_mat.aff12.1D ./subs/${sub}/rois/${sub}_T1w_SS_linear_anat2dti.nii_mat.aff12.1D
	cp ./subs/${sub}/${sub}_ses-01_dwi_unwarped_single_volume_02.nii ./subs/${sub}/rois/${sub}_ses-01_dwi_unwarped_single_volume_02.nii
	
	done

elif [[ ${prepropart} == "3" ]]; then

for sub in ${subjects[@]}
	do

	for roi in ${rois[@]}
		do	
		
		3dAllineate -prefix ./subs/${sub}/rois/${sub}_${roi}_dwi.nii -base ./subs/${sub}/${sub}_ses-01_dwi_unwarped_single_volume_02.nii -1Dmatrix_apply ./subs/${sub}/rois/${sub}_T1w_SS_linear_anat2dti.nii_mat.aff12.1D -input ./subs/${sub}/rois/${sub}_${roi}_anat.nii
		
		done
		
	done

elif [[ ${prepropart} == "4" ]]; then

for sub in ${subjects[@]}
	
	do
		
	echo 'Creating combined mask of ROIs for ${sub}'

	cd ./subs/${sub}/rois

	3dcalc -a ${sub}_B_VMPFC_dwi.nii -b ${sub}_DR_dwi.nii -c ${sub}_L_DMPFC_dwi.nii -d ${sub}_L_IPL_1_dwi.nii -e ${sub}_L_IPL_2_dwi.nii -f ${sub}_L_LC_dwi.nii -g ${sub}_L_MTG_1_dwi.nii -h ${sub}_L_MTG_2_dwi.nii -i ${sub}_R_IPL_dwi.nii -j ${sub}_R_LC_dwi.nii -k ${sub}_R_STG_dwi.nii -l ${sub}_VTA_dwi.nii -expr 'a+(2*b)+(3*c)+(4*d)+(5*e)+(6*f)+(7*g)+(8*h)+(9*i)+(10*j)+(11*k)+(12*l)' -prefix ${sub}_dwi_atlas.nii

	cd ../../../

	done

else
echo "${cyan}>>> WARNING: only 1, 2,3 or 4 is possible for prepropart variable ${white}<<<"
fi # if - which part of preprocessing
