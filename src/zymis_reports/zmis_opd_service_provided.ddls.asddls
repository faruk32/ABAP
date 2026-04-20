@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Service Providedd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_OPD_SERVICE_PROVIDED
  as select from ZHIMS_I_OPD_BILL
  association [1] to zvh_specialization_doctor as _int on $projection.int_doctor = _int.DoctorName
  association [1] to zvh_specialization_doctor as _ext on $projection.ext_doctor = _ext.DoctorName
{
  key opd_bill, //BILL NO 1.
  key _child1.slno,
  key payer,
  key payeruhid,
      zdate                           as billdate, //bill date 2.
      pat_name                        as patname, //patient Name 3.
      patient_id                      as patientid, //patient id 4.
      int_doctor,
      ext_doctor,
      cast( case when int_doctor is not initial
                    then  int_doctor
                  when ext_doctor is not initial
                     then  ext_doctor
                  when int_doctor is not initial and ext_doctor is not initial
                     then concat_with_space(int_doctor, ext_doctor, 2 )
                  else ''
            end as abap.char( 120 ) ) as doctor_name, //Doctor Name 5.

      cast( case when int_doctor is not initial
                    then  _int.Description
                  when ext_doctor is not initial
                     then  _ext.Description
                  when int_doctor is not initial and ext_doctor is not initial
                     then concat_with_space(_int.Description,  _ext.Description, 2 )
                  else ''
            end as abap.char( 120 ) ) as doctor_dept, // //Doctor Department 6.

      payername, //payer name 7.
      _child1.ser_pack                as serdesc, // Service description 8.

      cuky_field,
      @Semantics.quantity.unitOfMeasure: 'quan'
      _child1.quanty                  as unit, // service unit 9.
      _child1.quan,
      @Semantics.amount.currencyCode: 'cuky_field'
      _child1.charge                  as rate, // Rate per unit 10.
      // // Disc 11.
      _child1.disc                    as Discount,
      @Semantics.amount.currencyCode: 'cuky_field'
      _child1.amount                  as totalamount, //total Amount 12.

      /* Associations */
      _child1,
      _int,
      _ext
}
