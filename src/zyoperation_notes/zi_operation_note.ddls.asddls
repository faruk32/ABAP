@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Operation Note'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_OPERATION_NOTE
  as select from zoperation_note
{
  key zuuid              as Zuuid,
  key adm_id             as AdmId,
      patient_name       as PatientName,
      age                as Age,
      sex                as Sex,
      consultant         as Consultant,
      surgeon            as Surgeon,
      asst_surgeon       as AsstSurgeon,
      anaesthetist       as Anaesthetist,
      ot_nurse           as OtNurse,
      technician         as Technician,
      pre_diagnosis      as PreDiagnosis,
      surgical_procedure as SurgicalProcedure,
      incision_time      as IncisionTime,
      site               as Site,
      weight             as Weight,
      entry_date         as EntryDate,
      end_time           as EndTime,
      post_diagnosis     as PostDiagnosis,
      peri_complications as PeriComplications,
      operation_notes    as OperationNotes,
      findings           as Findings,
      procedure_notes    as ProcedureNotes,
      surgical_specimene as SurgicalSpecimene,
      drain              as Drain,
      special_lines      as SpecialLines,
      catheters          as Catheters,
      amt_blood_loss     as AmtBloodLoss,
      blood_transfused   as BloodTransfused,
      surgeon_name       as SurgeonName,
      surgeon_sign       as SurgeonSign,
      sys_date           as SysDates,
      sys_time           as SysTime,
      attachment         as Attachment,
      mimetype           as Mimetype,
      filename           as Filename,
      zcreatedby         as Zcreatedby,
      zcreatedat         as Zcreatedat,
      zchangedby         as Zchangedby,
      zlcllastchanged    as Zlcllastchanged,
      zlastchanged       as Zlastchanged
}
