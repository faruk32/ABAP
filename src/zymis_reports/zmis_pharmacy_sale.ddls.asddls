@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy Sales (Material & Qunatity)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity ZMIS_PHARMACY_SALE
  as select from ZHIMS_I_PHAR_drug_itm as _drug
    inner join   ZHIMS_I_PATIENT_REG   as pat_reg on pat_reg.customerid = _drug.ZpatientId
    inner join   ZC_Userlocation       as uloc    on uloc.user_cb           = $session.user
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
  association [1] to ZHIMS_I_zphar_rfnd as _PHARrfnd on  $projection.ZpharBillNo = _PHARrfnd.zrfndBillNo
                                                     and $projection.ZpatientId  = _PHARrfnd.UHID

{
  key  _drug.ZpatientId            as ZpatientId,
  key  _drug.ZpharBillNo           as ZpharBillNo,
  key  _drug.AdmId                 as AdmId,
  key  _drug.ItmNo                 as ItmNo,
  key  _drug.Stlocation            as Stlocation,
  key  _PHARrfnd.ZpatientId        as Docno,
       @Consumption.valueHelpDefinition: [
          { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
          ]
       pat_reg.zloc_detl           as Location,
       @Consumption.valueHelpDefinition: [{ entity.name: 'zvh_cust_status', entity.element: 'value_low', distinctValues: true,useForValidation: true }]
       @Consumption.filter:{multipleSelections: true, selectionType: #SINGLE}
       @EndUserText.label: 'Customer Status'
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       _drug._pharBill.ZcustStatus as customerstatus,
       _drug._pharBill.PatName     as Patname,
       _drug._pharBill.Payername   as payername,
       _drug._pharBill.Bedid       as Bednumber,
       _drug._pharBill.ZeffDate    as BillDate,
       _drug.DrugBatch             as DrugBatch,
       _drug.Drugdes               as DrugDes,
       _drug.MaterialGroup         as Matkl,
       _drug.Batch                 as Batch,
       _drug.ExpDt                 as ExpDt,
       _drug.CukyField             as CukyField,
       _drug.QuanField             as QuanField,
       @Semantics.amount.currencyCode: 'CukyField'
       _drug.Zrate                 as Zrate,
       @Semantics.quantity.unitOfMeasure: 'QuanField'
       _drug.Zqty                  as Zqty,
       ''                          as paddedqty,
       case _drug.Stlocation
             when 'KLOP' then 'KL01'
             when 'KLIP' then 'KL01'
             when 'SLOP' then 'SL01'
             when 'SLIP' then 'SL01'
             else
             ''
             end                   as PLANT,
       case _drug.Stlocation
       when 'KLOP' then 'KL01'
       when 'KLIP' then 'KL01'
       when 'SLOP' then 'SL01'
       when 'SLIP' then 'SL01'
       else
       ''
       end                         as Salesorg,
       _drug._pharBill,
       _PHARrfnd
}
