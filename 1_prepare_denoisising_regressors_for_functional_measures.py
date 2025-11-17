# Edit subjects
subjects=['sub-010005', 'sub-010010', 'sub-010015', 'sub-010016', 'sub-010017', 'sub-010019', 'sub-010020', 'sub-010022', 'sub-010024', 'sub-010027', 'sub-010029', 'sub-010030', 'sub-010031', 'sub-010032', 'sub-010033', 'sub-010034', 'sub-010040', 'sub-010056', 'sub-010060', 'sub-010062', 'sub-010066', 'sub-010069', 'sub-010070', 'sub-010072', 'sub-010074', 'sub-010076', 'sub-010077', 'sub-010083', 'sub-010084', 'sub-010100', 'sub-010126', 'sub-010136', 'sub-010137', 'sub-010150', 'sub-010163', 'sub-010168', 'sub-010183', 'sub-010191', 'sub-010192', 'sub-010197', 'sub-010201', 'sub-010202', 'sub-010203', 'sub-010207', 'sub-010213', 'sub-010214', 'sub-010218', 'sub-010220', 'sub-010224', 'sub-010226', 'sub-010228', 'sub-010229', 'sub-010253', 'sub-010256', 'sub-010265', 'sub-010269', 'sub-010270', 'sub-010304', 'sub-010310', 'sub-010313', 'sub-010316', 'sub-010318', 'sub-010321']

# Importing modules
import pandas as pd
import os
import statistics as stat

for sub in subjects:

    # Making data frames for regressors in each participant
    regressors = pd.DataFrame()

    # Loading in the tsv file with fmriprep-generated regressors
    fmriprep_regressors_path = os.path.join('~','noradrenameme', 'example_path', sub, 'ses-01', 'func', (sub + '_ses-01_task-rest_acq-AP_run-01_desc-confounds_timeseries.tsv'))
    fmriprep_regressors = pd.read_csv(fmriprep_regressors_path, sep = '\t')

    # Copying the derivatives of motion parameters
    regressors['trans_x_derivative1'] = fmriprep_regressors[['trans_x_derivative1']]
    regressors['trans_y_derivative1'] = fmriprep_regressors[['trans_y_derivative1']]
    regressors['trans_z_derivative1'] = fmriprep_regressors[['trans_z_derivative1']]
    regressors['rot_x_derivative1'] = fmriprep_regressors[['rot_x_derivative1']]
    regressors['rot_y_derivative1'] = fmriprep_regressors[['rot_y_derivative1']]
    regressors['rot_z_derivative1'] = fmriprep_regressors[['rot_z_derivative1']]

    # Adding demeaned motion parameters
    regressors['trans_x_demeaned'] = fmriprep_regressors['trans_x']-stat.mean(fmriprep_regressors['trans_x'])
    regressors['trans_y_demeaned'] = fmriprep_regressors['trans_y']-stat.mean(fmriprep_regressors['trans_y'])
    regressors['trans_z_demeaned'] = fmriprep_regressors['trans_z']-stat.mean(fmriprep_regressors['trans_z'])
    regressors['rot_x_demeaned'] = fmriprep_regressors['rot_x']-stat.mean(fmriprep_regressors['rot_x'])
    regressors['rot_y_demeaned'] = fmriprep_regressors['rot_y']-stat.mean(fmriprep_regressors['rot_y'])
    regressors['rot_z_demeaned'] = fmriprep_regressors['rot_z']-stat.mean(fmriprep_regressors['rot_z'])

    # Adding aCompCor CSF regressors
    a_comp_cor_components = [confound for confound in fmriprep_regressors.columns if 'c_comp_cor' in confound]

    for component in a_comp_cor_components:
        regressors[component] = fmriprep_regressors[component]
      
    # Saving the file for regressors in the GLM without cardiac data.
    regressors_path = os.path.join('~','noradrenameme', 'example_path', sub, 'ses-01', 'func', (sub + '_denoising_regressors.tsv'))
    regressors.to_csv(regressors_path, sep = '\t', index=False)
