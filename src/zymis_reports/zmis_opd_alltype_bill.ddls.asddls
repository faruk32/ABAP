@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mis For All Type of OPD Bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_OPD_ALLTYPE_BILL
  as select from ZHIMS_I_OPD_BILL
//  association [1] to ZHIMS_I_PATIENT_REG as _mob       on $projection.patient_id = _mob.customerid
  association [1] to I_BusinessUserBasic as _createdby on $projection.zcreatedby = _createdby.UserID
  association [1] to I_BusinessUserBasic as _changedby on $projection.zchngdby = _changedby.UserID
{
  key  opd_bill,
  key  payer,
  key  payeruhid,
  key  patient_id,
//  key  _mob.zpatient_id,
       payername,
       so,
       pat_name,
//       cast( case when _mob.zmob is not initial
//                     then _mob.zmob
//                   when _mob.zmob2 is not initial
//                      then  _mob.zmob2
//                   when _mob.zmob is not initial and _mob.zmob2 is not initial
//                      then concat(_mob.zmob , concat('&' , _mob.zmob2) )
//                   else ''
//             end as abap.char( 120 ) ) as pat_mobile,
       scheme,
       ref,
       vdate,
       zdate,
       ztime,
       tpa_cor,
       pat_src,
       ext_doctor,
       int_doctor,
       either,
       bill_settle,
       cuky_field,
       rcpt_flag,
       srdiscount,
       @Semantics.amount.currencyCode: 'cuky_field'
       gross_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       discount,
       @Semantics.amount.currencyCode: 'cuky_field'
       amount,
       bill_ref,
       @Semantics.amount.currencyCode: 'cuky_field'
       other_amount,
       oref,
       @Semantics.amount.currencyCode: 'cuky_field'
       net_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       refund_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       due_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       rcpt_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       cancel_amount,
       attachment,
       mimetype,
       filename,
       pres_attachment,
       pres_mimetype,
       pres_filename,
       _createdby.PersonFullName       as createdby,
       zcreatedby,
       zchngdby,
       _changedby.PersonFullName       as changedby,
       zlcllastchanged,
       zlastchanged,
       /* Associations */
       _child,
       _child1,
       _rcpt,
//       _mob,
       _createdby,
       _changedby

}
