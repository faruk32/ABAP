@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Refaral Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDOC_I_IPD_REF_DTLS
  as select from ZCONSULTANT_I_REFER
{
  key Zuuid,
      Uhid,
      InpNum,
      PatientName,
      Age,
      Sex,
      ConsultantName,
      Diagnosis,
      ReferDr,
      Department,
      Purpose,
      ReferralIntensity,
      Reason,
      Signature,
      ReasonDate,
      ReasonTime,
      Findings,
      OtherFinding,
      remarks,
      ConsName,
      ConsDate,
      ConsTime,
      ConsSign

}
