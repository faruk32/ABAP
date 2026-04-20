@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Consultant refer'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZCONSULTANT_I_REFER
  as select from zconsult_refer
{
  key zuuid              as Zuuid,
      uhid               as Uhid,
      inp_num            as InpNum,
      patient_name       as PatientName,
      age                as Age,
      sex                as Sex,
      consultant_name    as ConsultantName,
      diagnosis          as Diagnosis,
      refer_dr           as ReferDr,
      department         as Department,
      purpose            as Purpose,
      referral_intensity as ReferralIntensity,
      reason             as Reason,
      signature          as Signature,
      reason_date        as ReasonDate,
      reason_time        as ReasonTime,
      findings           as Findings,
      other_finding      as OtherFinding,
      remarks            as remarks,
      cons_name          as ConsName,
      cons_date          as ConsDate,
      cons_time          as ConsTime,
      cons_sign          as ConsSign,
      type               as Type,

      attachment         as Attachment,
      mimetype           as Mimetype,
      filename           as Filename,
      @Semantics.user.createdBy: true
      zcreatedby         as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat         as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby         as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged    as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged       as Zlastchanged
}
