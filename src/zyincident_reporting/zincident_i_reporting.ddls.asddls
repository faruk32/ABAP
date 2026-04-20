@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Inteface View for Incident Reporting Info'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZINCIDENT_I_REPORTING
  as select from zincident_report
{
  key uuid               as UUID,
  key incident_date      as IncidentDate,
      adm_id             as AdmId,
      /**  incident         as Incident,
        sentinel_event   as SentinelEvent, **/
      time               as Time,
      location           as Location,
      department         as Department,
      /**  staff            as Staff,
        inpatient        as Inpatient,
        outpatient       as Outpatient,
        visitors         as Visitors,
        outsource_staff  as OutsourceStaff,
        others           as Others, **/
      person_involved    as PersonInvolved,
      case person_involved
      when 'OTHERS' then cast( 'X' as abap_boolean preserving type )
      else cast( ''  as abap_boolean preserving type )
      end                as IsOthers,
      others_text        as OthersText,
      patient_name       as PatientName,
      uhid               as Uhid,
      age                as Age,
      sex                as Sex,
      staff_name         as StaffName,
      staff_desg         as StaffDesg,
      staff_dep          as StaffDep,
      clin_assoc_inc     as ClinAssocInc,
      med_inc            as MedInc,
      pers_acc_inj       as PersAccInj,
      sec_inc            as SecInc,
      fire_inc           as FireInc,
      lab_inc            as LabInc,
      rad_inc            as RadInc,
      equip_prop         as EquipProp,
      violence_abuse     as ViolenceAbuse,
      others_inc         as OthersInc,
      case others_inc
      when 'YES' then cast( 'X' as abap_boolean preserving type )
      else cast( ''  as abap_boolean preserving type )
      end                as IsOthersIncDescrip,
      others_inc_descrip as OthersIncDescrip,
      overview_inc       as OverviewInc,
      immediate_action   as ImmediateAction,
      med_interv         as MedInterv,
      case med_interv
      when 'YES' then cast( 'X' as abap_boolean preserving type )
      else cast( ''  as abap_boolean preserving type )
      end                as IsMedInterv,
      med_interv_exp     as MedIntervExp,
      report_name        as ReportName,
      report_dept        as ReportDept,
      involve_name       as InvolveName,
      involve_dep        as InvolveDep,
      supr_cmnt          as SuprCmnt,
      supr_name          as SuprName,
      supr_desig         as SuprDesig,
      supr_date          as SuprDate,
      supr_time          as SuprTime,
      incharge_cmnt      as InchargeCmnt,
      incharge_name      as InchargeName,
      incharge_desig     as InchargeDesig,
      incharge_date      as InchargeDate,
      incharge_time      as InchargeTime,
      rep_rec_name       as RepRecName,
      rep_rec_date       as RepRecDate,
      rep_rec_time       as RepRecTime,
      inc_rep_num        as IncRepNum,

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
