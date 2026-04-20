@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VALUE HELP FOR OPD BILL'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_OPD_BILL
  as select from zopd_bill as _OPD
  association [1] to zclinic_book        as _child on  $projection.OPDBILL   = _child.opd_id
                                                   and $projection.PAYER     = _child.payer
                                                   and $projection.payeruhid = _child.payeruhid

  association [1] to ZHIMS_I_PATIENT_REG as _head  on  $projection.PATIENTID = _head.customerid


{
       @EndUserText.label: 'OPD Bill'
  key  _OPD.opd_bill    as OPDBILL,
       @UI.hidden: true
  key  _OPD.payer       as PAYER,

       @UI.hidden: true
  key  _OPD.payeruhid   as payeruhid,
       @UI.hidden: true
  key  _OPD.patient_id  as PATIENTID,
       @UI.hidden: true
  key  _child.slno      as slno,
       @UI.hidden: true
       _OPD.payername   as PAYERNAME,
       @EndUserText.label: 'Patient Name'
       _OPD.pat_name    as PATIENTNAME,
       @UI.hidden: true
       _head.zgender    as GENDER,
       @UI.hidden: true
       _head.zage       as Age,
       @UI.hidden: true
       _head.zage_unit  as Age_unit,
       @UI.hidden: true
       _OPD.vdate       as OPDDATE,
       @EndUserText.label: 'Doctor Name'
       _child.docname   as DOCTORNAME,
       @UI.hidden: true
       _child.doctorid  as DOCTORID,
       @UI.hidden: true
       _OPD.cuky_field  as CUKY,
       @Semantics.amount.currencyCode: 'CUKY'
       @UI.hidden: true
       _OPD.net_amount  as NETAMOUNT,
       _child.book_date as bookdate,
       @Semantics.amount.currencyCode: 'CUKY'
       @UI.hidden: true
       _OPD.due_amount  as DUEAMOUNT,
       _child


}
where
      _OPD.either         = 'CL BOOKING'
  and _child.doctorid     is not initial
  and _child.refundstatus is initial
