@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ward Bed Occupency'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

@Metadata.allowExtensions: true
define view entity ZMIS_WARD_BED_OCCUPENCY
  as select distinct from ZVH_ADM_PAT_DETAILS
  association [1] to ZHIMS_I_IPD_DISCHARGE  as _discharge on  $projection.adm_id     = _discharge.Zadmissionid
                                                          and $projection.patient_id = _discharge.Zpatientid
  association [1] to ZHIMS_I_IPD_DISWARD    as _disward   on  $projection.adm_id     = _disward.Admissionid
                                                          and $projection.patient_id = _disward.Patientid
  association [1] to zbed_master_dtld       as _allocbed  on  $projection.alloc_bed = _allocbed.bedid

  association [1] to ZHIMS_I_ZIPD_FBILL_HDR as _Final     on  $projection.patient_id = _Final.PatientId


{
  key       patient_id,
  key       adm_id, //4
  key       _discharge.Zdischargeid,
  key       _disward.Diswardid,
  key       alloc_bed,
  key       currentbed1,
  key       currentbed1TYPE,
            cast( case when currentbed1 is not initial
                                  then  concat_with_space( currentbed1,currentbed1TYPE , 1 )
                                when currentbed1 is initial
                                   then  concat_with_space( alloc_bed, _allocbed.bed_type , 1 )
                                else ''
                          end  as abap.char( 120 ) )                         as bed, //1
            cast( case when _discharge.Zdischargeid is not initial
                            then  'DISCHARGED'
                          when _discharge.Zdischargeid is null
                             then  'ADMITTED'
                          else ''
                    end  as abap.char( 20 ))                                 as currentstate,
            zage,
            zage_unit,
            full_name, //3
            adm_date,
            adm_time,
            eff_date,  //5
            eff_time,
            ref_doc,
            @UI.multiLineText: true
            concat_with_space('Provisional Diagnosis:',
            concat_with_space('Pending Referral:', 'Discharge:', 50), 100)   as special_field, //11
            @UI.multiLineText: true
            concat_with_space('Imp.Investigation Results:',
            concat_with_space('Pending Investigation:', 'Others:', 50), 100) as special_field1, //11
            concatenated_doctor,
            adm_under, //6
            case
            when diswflag = 'DISWARD' then 'Re-Open'
            else '' end                                                      as diswflag,
            concatenated_kpname, //7
            kp_phone, //8
            concatenated_kp2name,
            kp2_phone,
            concatenated_Guardianname, //9
            payeruhid, //10
            _Final.Zmdate,

            _discharge,
            _disward

}
where
  _disward.Diswardid is null
