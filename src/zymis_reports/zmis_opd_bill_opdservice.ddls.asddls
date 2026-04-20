@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS For OPD Bill Service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_OPD_BILL_OPDSERVICE
  as select from ZHIMS_I_OPD_BILL
//  association [1] to ZHIMS_I_PATIENT_REG       as _pat     on $projection.patient_id = _pat.customerid
  association [1] to zvh_specialization_doctor as _int     on $projection.int_doctor = _int.DoctorName
  association [1] to zvh_specialization_doctor as _ext     on $projection.ext_doctor = _ext.DoctorName
  association [1] to I_BusinessUserBasic       as _changed on $projection.zchngdby = _changed.UserID
  association [1] to I_BusinessUserBasic       as _created on $projection.zcreatedby = _created.UserID
{
  key opd_bill                        as opd_bill,
  key payer,
  key payeruhid,
  key _child1.slno,
      payername                       as payername,
      patient_id                      as patient_id,
      pat_name                        as pat_name,
      either                          as either,
      vdate                           as vdate,
      zdate                           as zdate,
      ztime                           as ztime,
      int_doctor,
      ext_doctor,
      cast( case when int_doctor is not initial
                    then  int_doctor
                  when ext_doctor is not initial
                     then  ext_doctor
                  when int_doctor is not initial and ext_doctor is not initial
                     then concat_with_space(int_doctor, ext_doctor, 2 )
                  else ''
            end as abap.char( 120 ) ) as doctor_name,
      cast( case when int_doctor is not initial
                    then  _int.Description
                  when ext_doctor is not initial
                     then  _ext.Description
                  when int_doctor is not initial and ext_doctor is not initial
                     then concat_with_space(_int.Description,  _ext.Description, 2 )
                  else ''
            end as abap.char( 120 ) ) as doctor_dept,

      cuky_field,
      srdiscount                      as srdiscount,
      _child1.sermatnr                as servicecode,
      _child1.ser_pack                as servicepackage,
      _child1.disc                    as discountlineitem,
      _child1.remarks                 as remarks,
      _child1.refundstatus            as status,
      _child1.cancel_rsn              as cancel_rsn,
      _child1.quan                    as unitfield,
      @Semantics.quantity.unitOfMeasure: 'unitfield'
      _child1.quanty                  as qty,
      @Semantics.amount.currencyCode: 'cuky_field'
      _child1.charge                  as rateperunit,
      @Semantics.amount.currencyCode: 'cuky_field'
      _child1.amount                  as rate,
      @Semantics.amount.currencyCode: 'cuky_field'
      gross_amount                    as gross_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      discount                        as discount,
      @Semantics.amount.currencyCode: 'cuky_field'
      net_amount                      as net_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      refund_amount                   as refund_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      due_amount                      as due_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      rcpt_amount                     as rcpt_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      cancel_amount,
      zcreatedby,
      zchngdby,
      pat_name                        as payment_done,
      _changed.PersonFullName         as changed_by,
      _created.PersonFullName         as created_by,
//      _pat.zmob                       as patmobile,
      /* Associations */
      _child1,
      _int,
      _ext,
      _changed,
      _created
//      _pat
}
where
  either = 'OPD SERVIC'
