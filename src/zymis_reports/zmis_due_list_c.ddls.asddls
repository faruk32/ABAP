@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS Report : Due List'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZMIS_DUE_LIST_C
  as select from ZHIMS_I_IPD_ADM as adm

  association [*] to ZMIS_BED_ALLOCATION_C  as _item on  $projection.PatientId = _item.PatientId
                                                     and $projection.AdmId     = _item.AdmId
  //composition of target_data_source_name as _association_name
  //  association [*] to ZHIMS_I_IPD_BED        as _bed  on  $projection.PatientId = _bed.PatientId
  //                                                     and $projection.AdmId     = _bed.AdmId
  //  association [*] to ZHIMS_I_IPD_BED_ITEM    as _beditem  on  $projection.PatientId = _beditem.PatientId
  //                                                          and $projection.AdmId     = _beditem.AdmId
  association [*] to ZHIMS_I_ZIPD_FBILL_HDR as _bill on  $projection.PatientId = _bill.PatientId
                                                     and $projection.AdmId     = _bill.AdmId
                                                     and _bill.IpdBill         is not initial
  association [*] to ZMIS_FBILL_LIST_III    as _con  on  $projection.AdmId = _con.adm_id
  //                                                     and $projection.ipdbill = _con.ipd_bill

  //  association [*] to ZHIMS_I_ZBILL_HEAD_ITEM as _billitem on  $projection.PatientId = _billitem.PatientId
  //                                                                      and $projection.AdmId = _billitem.
  //  association [*] to ZHIMS_I_IPD_RCPT_HD    as _rcpt on  $projection.PatientId = _rcpt.Patientid
  //                                                     or  (
  //                                                         $projection.PatientId = _rcpt.Finalpid
  //                                                         and $projection.AdmId = _rcpt.Admissionno
  //                                                       )
  //                                                     or  (
  //                                                         $projection.PatientId = _rcpt.Advpatid
  //                                                         and $projection.AdmId = _rcpt.Admissionno
  //                                                       )
  association [*] to ZCAL_REC_NET_AMT       as _rcpt on  $projection.AdmId = _rcpt.Admissionno
{

        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
  key   adm.adm_id                                   as AdmId,
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
  key   adm.patient_id                               as PatientId,
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
  key   _bill.IpdBill                                as ipdbill,
  key   _item.slno,
        //  key _rcpt.Receiptid,
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
        adm.eff_date                                 as EffDate,
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
        adm.full_name                                as FullName,
        @Consumption.valueHelpDefinition: [
        { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
        adm.location,
        //      adm.adm_status                   as AdmStatus,
        //      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_PAT_STATUS', element: 'text' },useForValidation: true,distinctValues: true}]
        //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
        _bill.Status                                 as AdmStatus,
        //       @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerName'}
        //                    }]
        //      adm.payeruhid                    as Payer,
        adm.tpa                                      as TpaCorporate,
        adm.adm_under                                as AdmUnder,
        adm.adm_under2                               as AdmUnder2,
        adm.adm_under3                               as AdmUnder3,

        cast( case when adm_under is not initial and adm_under2 is initial and adm_under3 is initial
                      then  adm_under
                    when adm_under2 is not initial and adm_under is not initial and adm_under3 is initial
                       then concat (adm_under,concat(',',adm_under2))
                    when adm_under3 is not initial and adm_under2 is not initial and adm_under is not initial
                    then concat(adm_under,concat(',', concat(adm_under2, concat(',',adm_under3))))
                    else ''
              end  as abap.char( 200 ) )             as UnderDoc,

        adm.pat_impr                                 as PatImpression,
        @Consumption.valueHelpDefinition: [{ entity:{name: 'ZHIMS_I_IPD_ADM', element: 'pat_type'}}]
        adm.pat_type                                 as PatType,
        adm.payeruhid                                as PayerName,
        adm.payer                                    as PayerCat,
        case adm.payer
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
        end                                          as payer,
        //      _bed.BedId                                  as BedNo,
        //      _bed.BedType                                as BedType,
        adm.alloc_bed                                as BedNo,
        adm.chgbl_bed_typ                            as BedType,
        _item.currentbed1                            as CurrBed,
        _item.currentbed1TYPE                        as currBedty,
        _bill.Cuky                                   as Cuky,
        _rcpt.Cuky                                   as rcuky,
        @Semantics.amount.currencyCode: 'Cuky'
        _bill.Secamt                                 as SancAmt,
        @Semantics.amount.currencyCode: 'Cuky'
        _bill.Inslimit                               as Inslimit,
        @Semantics.amount.currencyCode: 'Cuky'
        _bill.PackageAmount                          as PackAmt,
        @Semantics.amount.currencyCode: 'Cuky'
        _bill.ZnetAmt                                as Amt,

        //      @Semantics.amount.currencyCode: 'Cuky'
        //            case when _con.NetAmt is not null
        //            then _bill.ZnetAmt + _con.NetAmt
        //            else _bill.ZnetAmt
        //            end                              as NetAmt,
        //      _bill.Amount                     as NetAmt,
        @Semantics.amount.currencyCode : 'Cuky'
        _con.NetAmt                                  as ConNetAmt,
        @Semantics.amount.currencyCode: 'Cuky'
        _rcpt.recamt                                 as Deposit,
        @Semantics.amount.currencyCode: 'Cuky'
        cast( _bill.misprodue as abap.curr( 13, 2 )) as DueAmt,
        //        _bill.misprodue                  as DueAmt,

        //      case when _rcpt.recamt is not null then _bill.BefrGrossAmount - _rcpt.recamt
        //      else _bill.BefrGrossAmount end   as DueAmt,
        //      _bill.Amount                     as DueAmt,
        //      _bed,
        //      _beditem,
        _bill,
        _con,
        _rcpt
}
