@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS reports for opd ctb'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */

define root view entity ZMIS_OP_CTB
  as select from ZHIMS_I_OPD_CTB_SLOTS as slot

   association [1] to   ZHIMS_I_PATIENT_REG   as pat_reg on $projection.Patientid = pat_reg.customerid
//    inner join   ZC_Userlocation       as uloc    on uloc.user_cb           = $session.user
//                                                  and(
//                                                    (
//                                                      uloc.Location         = pat_reg.zloc_detl
//                                                    )
//                                                    or(
//                                                      uloc.Location         = ''
//                                                      and pat_reg.zloc_detl = 'KOLKATA'
//                                                      or pat_reg.zloc_detl  = 'SILIGURI'
//                                                    )
//                                                  )
  association [1] to zhims_i_clinicz_book as _billctb on $projection.Patientid = _billctb.opd_id

{
  key slot.Doctorid,
  key slot.Slno,
  key slot.Bookdate, //12
  key slot.Slot, //16
  key slot.Telebookingid, //13
      @Consumption.valueHelpDefinition: [
          { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
          ]
  key slot.Location                  as keylocation,
      slot._parent.docname           as Doctorname, //11
      slot._parent.spec              as Department, //10
      slot.Patient, //2
      slot.Patientid, //1
      case _billctb.clinic_type
      when 'GENERAL' then 'General Clinic'
      when 'SUNDAY' then 'Sunday Clinic'
      when 'SPECIAL' then 'Special Clinic'
      when 'TELE' then 'Tele Medicine'
      when 'PAED' then 'Paed Nephro Uro Clinic'
      else 'Special Clinic'
      end                            as clinicname, //9
      pat_reg.concatenated_add       as Address,    //3
      pat_reg.zpin_code              as pincode,    //6
      pat_reg.zcity                  as city, //5
      pat_reg.zlocality              as locality, //4
      _billctb.opd_id                as OPD_BILL, //14
      _billctb._parent.zdate         as Billdate, //15
      cast( case  when slot.Mob is not initial
                    then slot.Mob
                  when slot.Mob is initial and pat_reg.zmob is not initial and pat_reg.zmob2 is not initial
                     then  concat_with_space(pat_reg.zmob , pat_reg.zmob2 , 1)
                  when slot.Mob is initial and pat_reg.zmob is not initial and pat_reg.zmob2 is initial
                     then pat_reg.zmob
                  else ''
            end as abap.char( 30 ) ) as Mob, //7

      slot.payername, //8

      slot._parent,
      //      _docsch,


      _billctb
      //    _association_name // Make association public
}
where
  slot.Patient is not initial
