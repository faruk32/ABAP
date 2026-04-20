@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Shift Change'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZSHIFT_I_CHNG
  as select from zshift_changes
{
  key zuid                as Zuid,
  key patientid           as Patientid,
      patientname         as Patientname,
      adm_date            as AdmDate,
      age                 as Age,
      gender              as Gender,
      consultant          as Consultant,
      shift               as Shift,
      diagnosis           as Diagnosis,
      p_complaints        as PComplaints,
      c_complaints        as CComplaints,
      medical             as Medical,
      fall_score          as FallScore,
      dvt_score           as DvtScore,
      braden_score        as BradenScore,
      restraint           as Restraint,
      case restraint
      when 'YES' then cast( 'X' as abap_boolean preserving type )
      else cast( ''  as abap_boolean preserving type )
      end                 as RSpecbool,
      r_specify           as RSpecify,
      case infection
      when 'YES' then cast( 'X' as abap_boolean preserving type )
      else cast( ''  as abap_boolean preserving type )
      end                 as ISpecbool,
      infection           as Infection,
      i_specify           as ISpecify,
      precaution          as Precaution,
      shift_date          as ShiftDate,
      shift_time          as ShiftTime,
      vital_sign          as VitalSign,
      pain_score          as PainScore,
      reassessment        as Reassessment,
      gcs                 as Gcs,
      allergy             as Allergy,
      case allergy
      when 'YES' then cast( 'X' as abap_boolean preserving type )
      else cast( ''  as abap_boolean preserving type )
      end                 as ASpecbool,
      a_specify           as ASpecify,
      diet                as Diet,
      c_diet              as CDiet,
      abnormal            as Abnormal,
      abnormnal_action    as AbnormnalAction,
      new_signs           as NewSigns,
      sign_action         as SignAction,
      blood               as Blood,
      iv_line             as IvLine,
      lab_invest          as LabInvest,
      lab_pending         as LabPending,
      radiology           as Radiology,
      radio_pending       as RadioPending,
      intake              as Intake,
      lunch               as Lunch,
      dinner              as Dinner,
      iv_drips            as IvDrips,
      iv_drops            as IvDrops,
      infusion            as Infusion,
      urine               as Urine,
      stools              as Stools,
      emesis              as Emesis,
      drains              as Drains,
      ostomy              as Ostomy,
      goals               as Goals,
      referral            as Referral,
      procedures          as Procedures,
      investigation       as Investigation,
      radio_invest        as RadioInvest,
      discharge           as Discharge,
      discharge_planned   as DischargePlanned,
      other               as Other,
      handover            as HandOver,
      handover_given_by   as HandOverGivenBy,
      handover_given_time as HandOverGivenTime,
      handover_rcv_by     as HandOverRcvBy,
      handover_rcv_time   as HandOverRcvTime,
      attachment          as Attachment,
      mimetype            as Mimetype,
      filename            as Filename,
      zcreatedby          as Zcreatedby,
      zcreatedat          as Zcreatedat,
      zchangedby          as Zchangedby,
      zlcllastchanged     as Zlcllastchanged,
      zlastchanged        as Zlastchanged
}
