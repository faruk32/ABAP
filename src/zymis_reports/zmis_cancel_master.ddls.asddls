@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CANCEL MASTER'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_CANCEL_MASTER
  as select from ZTF_CANCEL_MASTER   as can_master
  //  association [1..1] to ZHIMS_PATIENT_DETAILS as pat_reg on pat_reg.customerid = can_master.patient_id
  //  **************************************
  //  location wise fiteration added on 17.11.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = can_master.patient_id
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = pat_reg.zloc_detl
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and pat_reg.zloc_detl = 'KOLKATA'
                                                    or pat_reg.zloc_detl  = 'SILIGURI'
                                                  )
                                                )

{
        @EndUserText.label: 'Bill Type'
  key   can_master.bill_type,
  key   can_master.bill_no,
  key   can_master.bill_item,
        @UI.hidden: true
  key   can_master.sub_bill,
        @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
        @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
        @UI.selectionField: [{ position: 15 }]
        pat_reg.zloc_detl as location,
        can_master.cancel_date,
        can_master.cancel_time,
        can_master.bill_date,
        can_master.item_desc,
        can_master.item_matnr,
        @EndUserText.label: 'Doctor Id'
        can_master.doctor_id,
        @EndUserText.label: 'Doctor Name'
        can_master.doctor_name,
        can_master.patient_id,
        @Semantics.amount.currencyCode: 'CUKY'
        can_master.gross_bill_amt,
        @Semantics.amount.currencyCode: 'CUKY'
        can_master.cancel_amt,
        can_master.cancel_remark,
        can_master.CUKY
}
