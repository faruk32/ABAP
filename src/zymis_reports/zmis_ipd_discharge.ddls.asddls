@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS Report for IPD Discharge'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZMIS_IPD_DISCHARGE
  as select distinct from ZHIMS_I_IPD_ADM
  association [*] to ZHIMS_I_PATIENT_REG    as _reg     on  $projection.patient_id = _reg.customerid
  association [1] to ZHIMS_I_IPD_DISCHARGE  as _disch   on  $projection.patient_id = _disch.Zpatientid
                                                        and $projection.adm_id     = _disch.Zadmissionid
  association [*] to ZMIS_BED_ALLOCATION_C  as _bed     on  $projection.patient_id = _bed.PatientId
                                                        and $projection.adm_id     = _bed.AdmId
  //  association [*] to ZHIMS_I_ZIPD_FBILL_HDR as _fbill   on  $projection.patient_id = _fbill.PatientId
  //                                                        and $projection.adm_id     = _fbill.AdmId
  //  association [*] to ZCALULATE_AMOUNT       as _phar    on  $projection.patient_id = _phar.zpatient_id
  //                                                        and $projection.adm_id     = _phar.zipd_patient_id
  association [*] to ZHIMS_I_IPD_DISCH_SUMM as _summ    on  $projection.patient_id = _summ.patient_id
                                                        and $projection.adm_id     = _summ.adm_id
  //  association [*] to ZHIMS_I_IPD_RCPT_HD    as _rhdr    on  $projection.adm_id = _rhdr.Admissionno
  //  association [*] to ZHIMS_I_IPD_RCPT_ITEM  as _ritem   on  $projection.adm_id = _ritem.Admissionno
  association [*] to ZI_PAYER               as _offcode on  $projection.ofc_code = _offcode.offcode



  association [1] to ZMIS_FBILL_LIST_II     as _part1   on  $projection.adm_id = _part1.admno
  association [*] to ZMIS_FBILL_LIST_III    as _part2   on  $projection.adm_id = _part2.adm_id

{
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
  key     patient_id,


          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
  key     adm_id,
  key     _bed.slno                                     as bno,
  key     _disch.Zdischargeid,
          @Consumption.valueHelpDefinition: [
             { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
          location,
          //  key   _ritem.Slno,
          //  key _phar.zphar_bill_no,
          zage,
          @ObjectModel.text.element:['zage']
          zage_unit,
          //      zblood_grp,
          zgender,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          full_name,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          adm_date,
          //         as adm_datn,
          adm_time,
          //        ext_ref_doc,
          //        int_ref_doc,
          adm_under,
          //        adm_under2,
          //        adm_under3,
          @ObjectModel.text.element: [ 'chgbl_bed_typ' ]
          alloc_bed,
          chgbl_bed_typ,

          _bed.currentbed,
          @ObjectModel.text.element: [ 'currentbed' ]
          _bed.Changablebed,

          //          case when _bed.currentbed is not initial
          //          then _bed.currentbed
          //          else alloc_bed
          //          end                                           as presentBed,
          //          @ObjectModel.text.element: [ 'presentBed' ]
          //          case when _bed.Changablebed is not initial
          //          then _bed.Changablebed
          //          else chgbl_bed_typ
          //          end                                           as presentBedty,

          _bed.currentbed1,
          _bed.currentbed1TYPE,
          @ObjectModel.text.element: [ 'presentBedty' ]
          case when _bed.currentbed1 is not initial
          then _bed.currentbed1
          else alloc_bed
          end                                           as presentBed,

          case when _bed.currentbed1TYPE is not initial
          then _bed.currentbed1TYPE
          else chgbl_bed_typ
          end                                           as presentBedty,

          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
//          @Consumption.filter.hidden: true
          @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_PAYER_NAME', entity.element: 'text', distinctValues: true,useForValidation: true }]
          @Consumption.filter:{multipleSelections: true, selectionType: #SINGLE}
          @EndUserText.label: 'Payer Category'
          case payer
          when 'ZCGH' then 'CGHS'
          when 'ZCOR' then 'Corporate'
          when 'ZIND' then 'Individual'
          when 'ZINS' then 'Insurance'
          when 'ZTPA' then 'TPA'
          when 'ZTPC' then 'TPA Corporate'
          when 'ZWBH' then 'WBHS'
          when 'ZPPN' then 'PPN'
          else
          ''
          end                                           as payer,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          @EndUserText.label: 'Payer'
          payeruhid,
          pat_impr,
          adm_status,
          daycare,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          _disch.Zdate                                  as Disdate,
          _disch.Ztime                                  as Distime,
          @Consumption.valueHelpDefinition: [{ entity:{
          name: 'ZVH_DISCHARGETYPE', element: 'text'},
          useForValidation: true,
          distinctValues: true
          } ]
          _disch.Zdischargedesc,
          ofc_code,
          _offcode.area,
          _offcode.desig,
          _offcode.yadd,
          _reg.zcity,
          _reg.concatenated_add,
          _reg.zps,
          _reg.zpin_code,
          _reg.zmob,
          //          _rhdr.Receiptid,
          //          @Semantics.amount.currencyCode: 'Cuky'
          //          _rhdr.Receiptamount,
          //          _rhdr.Paydate,
          //          @Semantics.amount.currencyCode : 'icuky'
          //          _ritem.Ipdamount                              as Recamt,
          //          @ObjectModel.text.element: [ 'Recamt' ]
          //          _ritem.Paymentmode                            as Paymode,
          //          _fbill.IpdBill,
          _part1.fbillno                                as IpdBill,
          @Semantics.amount.currencyCode: 'cuky'
          //          _part1.fbillValue                             as fbillAmt1,
          cast( case when _part1.mischeck is not initial
                  then cast( _part1.fbillValue as abap.dec( 13, 2 ))
                  else 0
               end as abap.dec( 13, 2 )  )              as fbillAmt1,
          @Semantics.amount.currencyCode: 'cuky'
          _part2.NetAmt                                 as fbillAmt2,
          @Semantics.amount.currencyCode: 'cuky'
          _part1.paidAmt                                as recpt1,
          @Semantics.amount.currencyCode: 'cuky'
          _part2.rcptAmt                                as recpt2,
          @Semantics.amount.currencyCode: 'cuky'
          _part1.pharmacy                               as Phamt,
          _summ.diag,
          _part1.cuky                                   as cuky,
          dats_days_between( adm_date ,  _disch.Zdate ) as nofday,

          _part1.status,

          abap.char''                                   as Paydate,
          abap.char''                                   as Paymode,
          _reg,
          _disch,
          _bed,
          //          _fbill,
          //          _phar,
          _summ,
          //          _rhdr,
          //          _ritem,
          _offcode,
          _part1,
          _part2

}
where
      _disch.Zdischargeid is not initial
  and _part1.status       = 'FINAL'
