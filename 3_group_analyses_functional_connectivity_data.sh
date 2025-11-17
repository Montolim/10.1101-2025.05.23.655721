
#This script should be run in the folder containing all the subjects

#Specify the TAS domains for which you want to run the analysis
domains='TAS_Identification TAS_Describing TAS_ExternalThinking TAS_OverallScore'

#Specify the seeds of functional connectivity analyses
rois='DR VTA L_LC R_LC L_STG0 R_STG0 L_STG2 R_STG2'

#Loop for running the analysis

for dom in ${domains[@]}

do

    for roi in ${rois[@]}

    do

3dMVM -prefix ./results/${roi}_${dom}.nii -jobs 8 \
-bsVars 'Age+Gender+'${dom} \
-qVars 'Age,'${dom} \
-mask ./results/MNI_mask.nii \
-resid ./results/${roi}_${dom}_resid.nii \
-SS_type 2 \
-dataTable \
Subj	Gender	Age	TAS_Identification	TAS_Describing	TAS_ExternalThinking	TAS_OverallScore	InputFile \
sub-010005	M	27.5	19	7	16	42	./sub-010005/sub-010005_${roi}_corr.nii \
sub-010010	M	27.5	21	17	19	57	./sub-010010/sub-010010_${roi}_corr.nii \
sub-010015	M	22.5	14	20	19	53	./sub-010015/sub-010015_${roi}_corr.nii \
sub-010016	F	27.5	8	8	11	27	./sub-010016/sub-010016_${roi}_corr.nii \
sub-010017	M	22.5	23	19	17	59	./sub-010017/sub-010017_${roi}_corr.nii \
sub-010019	F	22.5	13	14	7	34	./sub-010019/sub-010019_${roi}_corr.nii \
sub-010020	M	22.5	7	9	20	36	./sub-010020/sub-010020_${roi}_corr.nii \
sub-010022	M	22.5	17	15	19	51	./sub-010022/sub-010022_${roi}_corr.nii \
sub-010024	M	22.5	15	21	16	52	./sub-010024/sub-010024_${roi}_corr.nii \
sub-010027	M	22.5	13	18	15	46	./sub-010027/sub-010027_${roi}_corr.nii \
sub-010029	F	32.5	14	14	15	43	./sub-010029/sub-010029_${roi}_corr.nii \
sub-010030	M	22.5	8	17	18	43	./sub-010030/sub-010030_${roi}_corr.nii \
sub-010031	F	22.5	17	15	20	52	./sub-010031/sub-010031_${roi}_corr.nii \
sub-010032	F	22.5	14	11	10	35	./sub-010032/sub-010032_${roi}_corr.nii \
sub-010033	F	22.5	10	18	16	44	./sub-010033/sub-010033_${roi}_corr.nii \
sub-010034	M	27.5	8	13	14	35	./sub-010034/sub-010034_${roi}_corr.nii \
sub-010040	F	22.5	15	14	18	47	./sub-010040/sub-010040_${roi}_corr.nii \
sub-010056	M	22.5	9	14	18	41	./sub-010056/sub-010056_${roi}_corr.nii \
sub-010062	F	27.5	12	13	16	41	./sub-010062/sub-010062_${roi}_corr.nii \
sub-010066	M	27.5	12	10	15	37	./sub-010066/sub-010066_${roi}_corr.nii \
sub-010069	M	22.5	9	22	11	42	./sub-010069/sub-010069_${roi}_corr.nii \
sub-010070	M	22.5	10	12	14	36	./sub-010070/sub-010070_${roi}_corr.nii \
sub-010072	M	27.5	9	8	8	25	./sub-010072/sub-010072_${roi}_corr.nii \
sub-010074	M	32.5	10	11	11	32	./sub-010074/sub-010074_${roi}_corr.nii \
sub-010076	F	27.5	19	17	17	53	./sub-010076/sub-010076_${roi}_corr.nii \
sub-010077	F	22.5	8	8	14	30	./sub-010077/sub-010077_${roi}_corr.nii \
sub-010083	F	22.5	12	6	9	27	./sub-010083/sub-010083_${roi}_corr.nii \
sub-010084	F	22.5	11	14	17	42	./sub-010084/sub-010084_${roi}_corr.nii \
sub-010100	M	27.5	12	18	9	39	./sub-010100/sub-010100_${roi}_corr.nii \
sub-010126	F	22.5	9	10	18	37	./sub-010126/sub-010126_${roi}_corr.nii \
sub-010136	M	27.5	14	14	14	42	./sub-010136/sub-010136_${roi}_corr.nii \
sub-010137	F	27.5	10	15	10	35	./sub-010137/sub-010137_${roi}_corr.nii \
sub-010163	F	27.5	11	10	15	36	./sub-010163/sub-010163_${roi}_corr.nii \
sub-010168	F	27.5	11	15	15	41	./sub-010168/sub-010168_${roi}_corr.nii \
sub-010183	M	22.5	22	20	16	58	./sub-010183/sub-010183_${roi}_corr.nii \
sub-010191	M	27.5	9	18	18	45	./sub-010191/sub-010191_${roi}_corr.nii \
sub-010192	M	27.5	13	17	17	47	./sub-010192/sub-010192_${roi}_corr.nii \
sub-010197	F	22.5	25	22	14	61	./sub-010197/sub-010197_${roi}_corr.nii \
sub-010201	M	27.5	14	10	8	32	./sub-010201/sub-010201_${roi}_corr.nii \
sub-010202	M	22.5	12	13	17	42	./sub-010202/sub-010202_${roi}_corr.nii \
sub-010203	M	27.5	8	14	14	36	./sub-010203/sub-010203_${roi}_corr.nii \
sub-010207	M	22.5	17	13	12	42	./sub-010207/sub-010207_${roi}_corr.nii \
sub-010213	M	27.5	22	20	7	49	./sub-010213/sub-010213_${roi}_corr.nii \
sub-010214	M	27.5	12	18	13	43	./sub-010214/sub-010214_${roi}_corr.nii \
sub-010218	M	27.5	8	6	13	27	./sub-010218/sub-010218_${roi}_corr.nii \
sub-010220	M	32.5	11	21	17	49	./sub-010220/sub-010220_${roi}_corr.nii \
sub-010224	M	27.5	12	15	10	37	./sub-010224/sub-010224_${roi}_corr.nii \
sub-010226	M	27.5	17	16	17	50	./sub-010226/sub-010226_${roi}_corr.nii \
sub-010228	M	22.5	11	10	16	37	./sub-010228/sub-010228_${roi}_corr.nii \
sub-010229	M	32.5	12	12	14	38	./sub-010229/sub-010229_${roi}_corr.nii \
sub-010253	M	27.5	10	19	15	44	./sub-010253/sub-010253_${roi}_corr.nii \
sub-010256	F	27.5	8	10	16	34	./sub-010256/sub-010256_${roi}_corr.nii \
sub-010269	M	22.5	11	14	15	40	./sub-010269/sub-010269_${roi}_corr.nii \
sub-010270	F	22.5	10	10	12	32	./sub-010270/sub-010270_${roi}_corr.nii \
sub-010304	M	22.5	17	19	8	44	./sub-010304/sub-010304_${roi}_corr.nii \
sub-010310	M	22.5	19	15	8	42	./sub-010310/sub-010310_${roi}_corr.nii \
sub-010313	M	27.5	16	19	12	47	./sub-010313/sub-010313_${roi}_corr.nii \
sub-010316	M	32.5	10	14	13	37	./sub-010316/sub-010316_${roi}_corr.nii \
sub-010318	M	22.5	9	10	7	26	./sub-010318/sub-010318_${roi}_corr.nii \
sub-010321	F	22.5	15	19	15	49	./sub-010321/sub-010321_${roi}_corr.nii \

    done

done

#In order to calculate the cluster-level thresholds, we used the 3dFWHMx and 3dClustSim programs available as a part of AFNI.

#First using the residual files from the previous analysis as input to 3dFWHMx we calculated the smoothness of the residuals (noise)
#Examplary line:  3dFWHMx -input ${roi}_${dom}_resid.nii -mask MNI_mask.nii -ACF ./voxel_threshold/${dom}_acf

#Secondly using 3dClustSim we calculated the cluster level threshold for the analysis' outcomes (the numbers following the -ACF flag are taken from the output of the previous command)
#Examplary line: 3dClustSim -ACF 0.636629  3.36746  11.508  -mask MNI_mask.nii -pthr 0.001 -athr 0.05 -prefix ./voxel_threshold/TAS_Identification_threshold.1D