@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Requistion Form'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZREQUISTION_I_FORM
  as select from zrequisition_frm
  //composition of target_data_source_name as _association_name
{
  key zuid                as Zuid,
      patient_name        as PatientName,
      patient_code        as PatientCode,
      age                 as Age,
      sex                 as Sex,
      bed_num             as BedNum,
      consultant          as Consultant,
      clinical_history    as ClinicalHistory,
      usg_whole_abd       as UsgWholeAbd,
      usg_upper_abd       as UsgUpperAbd,
      usg_lower_abd       as UsgLowerAbd,
      usg_kub             as UsgKub,
      usg_pelvis          as UsgPelvis,
      usg_pregnancy       as UsgPregnancy,
      other_comment       as OtherComment,
      other_type          as OtherType,
      xray_comment        as XrayComment,
      xray_type           as XrayType,
      doppler_comment     as DopplerComment,
      doppler_type        as DopplerType,
      entry_date          as EntryDate,
      sign_det            as SignDetail,
      radiologist_comment as RadiologistComment,
      attachment          as Attachment,
      mimetype            as Mimetype,
      filename            as Filename,
      zcreatedby          as Zcreatedby,
      zcreatedat          as Zcreatedat,
      zchangedby          as Zchangedby,
      zlcllastchanged     as Zlcllastchanged,
      zlastchanged        as Zlastchanged
}
