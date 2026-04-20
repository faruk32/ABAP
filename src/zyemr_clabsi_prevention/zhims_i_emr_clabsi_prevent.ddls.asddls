@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For EMR CLABSI PREVENT'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_EMR_CLABSI_PREVENT
  as select from zclabsi_prevent
  composition [0..*] of ZHIMS_I_EMR_CLABSI_MAIN_BUND as _MainBundle
{
  key zuuid,
  key admissionid,
      patient_id,
      patient_name,
      age,
      sex,
      consultant,
      zdate,
      ztime,
      dateinsert,
      shiftinsert,
      no_days,
      surg_hand,
      maimal_barrier,
      chlor_skin,
      proper_site,
      proper_drap,
      docname,
      number_attempts,
      attachment,
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _MainBundle // Make association public
}
