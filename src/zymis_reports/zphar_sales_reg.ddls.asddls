@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy Sales Register'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK", "CARDINALITY_CHECK" ]  } */
define view entity ZPHAR_SALES_REG
  as select from ZHIMS_I_PHAR_BILL
  association [1] to zvh_specialization_doctor as _int       on  $projection.ZhospDr = _int.DoctorName
  association [1] to zvh_specialization_doctor as _ext       on  $projection.ZrefDr = _ext.DoctorName
  association [1] to ZHIMS_I_zphar_rcpt        as _rcpt      on  $projection.ZpharBillNo = _rcpt.BillNo
                                                             and $projection.ZpatientId  = _rcpt.ZpatientId
                                                             and _rcpt.Rcptno            is not initial
  association [1] to I_BusinessUserBasic       as _createdby on  $projection.ZcreatedBy = _createdby.UserID
  association [1] to I_BusinessUserBasic       as _changedby on  $projection.ZchangedBy = _changedby.UserID

{
  key ZpatientId, //patient code 4.
  key ZpharBillNo, //bill no 2.
      PatName, //patient name 5.
      Zdate,
      ZeffDate, //sale date 1.
      ZeffTime, //sale time 3.
      Payername, // payer name 6.
      @Consumption.valueHelpDefinition: [
      { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
      ]
      location, // Location 0.
      case ZcustStatus
      when 'IPD PATIEN' then 'I'
      when 'OPD PATIEN' then 'O'
      when 'EXT PATIEN' then 'E'
      when 'REG PATIEN' then 'R'
      else ''
      end                                        as zcust_status, // CUSTOMER STATUS 8.
      cast( case when ZipdPatientId is not initial
                    then  ZipdPatientId
                  when ZopdPatientId is not initial
                     then  ZopdPatientId
                  when ZregPatientId is not initial
                  then ZregPatientId
                  when ZextCust is not initial
                  then ZextCust
                  else ''
            end  as zpatient_id preserving type) as IPDOPDCode, // IPD/OPD CODE 7.
      ZrefDr,
      ZhospDr,
      cast( case when ZhospDr is not initial
                    then  ZhospDr
                  when ZrefDr is not initial
                     then  ZrefDr
                  when ZhospDr is not initial and ZrefDr is not initial
                     then concat_with_space(ZhospDr, ZrefDr, 2 )
                  else ''
            end as abap.char( 120 ) )            as doctor_name, //Doctor Name 9.

      cast( case when ZhospDr is not initial
                    then  _int.Description
                  when ZrefDr is not initial
                     then  _ext.Description
                  when ZhospDr is not initial and ZrefDr is not initial
                     then concat_with_space(_int.Description,  _ext.Description, 2 )
                  else ''
            end as abap.char( 120 ) )            as doctor_dept, // //Doctor Department 10.
      ZbillSetlmnt, //SETTLEMENT 11.
      CukyField,
      @Semantics.amount.currencyCode: 'cukyfield'
      round( ZnetAmt, 0 )                        as net_amt, //BILL AMOUNT 12
      @Semantics.amount.currencyCode: 'cukyfield'
      _rcpt.RecptAmt                             as RecptAmt, //RCPT AMOUNT 13.
      @Semantics.amount.currencyCode: 'cukyfield'
      _rcpt.TotalDueAmt                          as dueamt, // DUE AMOUNT 14.
      ZHIMS_I_PHAR_BILL.ZcreatedBy,
      ZHIMS_I_PHAR_BILL.ZchangedBy,

      _createdby.PersonFullName                  as createdby,
      ZcreatedAt,

      _changedby.PersonFullName                  as changedby,
      _rcpt,
      _int,
      _ext

}
