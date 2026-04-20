@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Create MIS fbill list2'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YFBILL_LIST_II
  as select from ZTF_FBILL_LIST_II
  association [*] to ZMIS_FBILL_LIST_III as _con on  $projection.admno   = _con.adm_id
                                                 and $projection.fbillno = _con.ipd_bill
{
  key       patientId,
  key       admno,
  key       fbillno,
            patientname,
            packName,
            payer,
            payerCat,
            @UI.hidden: true
            status,
            @UI.hidden: true
            poststatus,
            case when poststatus is not initial
            then 'POST'
            else ''
            end                          as post,
            @Semantics.amount.currencyCode : 'cuky'
            secamt,
            @Semantics.amount.currencyCode : 'cuky'
            BedCharge,
            @Semantics.amount.currencyCode : 'cuky'
            InvestCharge,
            @Semantics.amount.currencyCode : 'cuky'
            pharmacy,
            @Semantics.amount.currencyCode : 'cuky'
            DocFees,
            @Semantics.amount.currencyCode : 'cuky'
            implant,
            @Semantics.amount.currencyCode : 'cuky'
            Opcharge,
            @Semantics.amount.currencyCode : 'cuky'
            EquipCharge,
            @Semantics.amount.currencyCode : 'cuky'
            OthCharge,
            @Semantics.amount.currencyCode : 'cuky'
            PharConsum,
            @Semantics.amount.currencyCode : 'cuky'
            Phardpco,
            @Semantics.amount.currencyCode : 'cuky'
            AnnexAmt,
            @Semantics.amount.currencyCode : 'cuky'
            AdmPackAmt,
            @Semantics.amount.currencyCode : 'cuky'
            Misc,
            @Semantics.amount.currencyCode : 'cuky'
            SerPackAmt,
            @Semantics.amount.currencyCode : 'cuky'
            SrvChg,
            @Semantics.amount.currencyCode : 'cuky'
            GstValue,
            @Semantics.amount.currencyCode : 'cuky'
            PharRfnd,
            @Semantics.amount.currencyCode : 'cuky'
            Disc,
            @Semantics.amount.currencyCode : 'cuky'
            Beddisc,
            @Semantics.amount.currencyCode : 'cuky'
            Investdisc,
            @Semantics.amount.currencyCode : 'cuky'
            pharmacydisc,
            @Semantics.amount.currencyCode : 'cuky'
            DocFeesdisc,
            @Semantics.amount.currencyCode : 'cuky'
            implantdisc,
            @Semantics.amount.currencyCode : 'cuky'
            Opdisc,
            @Semantics.amount.currencyCode : 'cuky'
            Equipdisc,
            @Semantics.amount.currencyCode : 'cuky'
            Othdisc,
            @Semantics.amount.currencyCode : 'cuky'
            PharConsumedisc,
            @Semantics.amount.currencyCode : 'cuky'
            Miscdisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when Beddisc is not initial
            then (BedCharge - Beddisc)
            else BedCharge
            end                          as Afbeddisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when Investdisc is not initial
            then (InvestCharge - Investdisc)
            else InvestCharge
            end                          as AfInvestdisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when pharmacydisc is not initial
            then (pharmacy - pharmacydisc)
            else pharmacy
            end                          as Afpharmacydisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when DocFeesdisc is not initial
            then (DocFees - DocFeesdisc)
            else DocFees
            end                          as AfDocFeesdisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when implantdisc is not initial
            then (implant - implantdisc)
            else implant
            end                          as Afimplantdisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when Opdisc is not initial
            then (Opcharge - Opdisc)
            else Opcharge
            end                          as AfOpdisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when Equipdisc is not initial
            then (EquipCharge - Equipdisc)
            else EquipCharge
            end                          as AfEquipdisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when Othdisc is not initial
            then (OthCharge - Othdisc)
            else OthCharge
            end                          as AfOthdisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when PharConsumedisc is not initial
            then (PharConsum - PharConsumedisc)
            else PharConsum
            end                          as AfPharConsumedisc,

            @Semantics.amount.currencyCode : 'cuky'
            case when Miscdisc is not initial
            then (Misc - Miscdisc)
            else Misc
            end                          as AfMiscdisc,


            @Semantics.amount.currencyCode : 'cuky'
            grossValue,
            @Semantics.amount.currencyCode : 'cuky'
            //            case when (PharRfnd is not initial) or ( AnnexAmt is not initial) or ( Disc is not initial )
            //            then
            //            ( ( grossValue - PharRfnd ) - ( AnnexAmt + Disc ) )
            //            else grossValue
            //            end         as fbillValue,
            round( fbillValue , 0 )      as fbillValue,
            @Semantics.amount.currencyCode : 'cuky'
            round( AfterdNetAmount , 0 ) as AfterdNetAmount,
            @Semantics.amount.currencyCode : 'cuky'
            bfadmpaidAmt,
            @Semantics.amount.currencyCode : 'cuky'
            advpaidAmt,
            @Semantics.amount.currencyCode : 'cuky'
            paidAmt,
            @Semantics.amount.currencyCode : 'cuky'
            bfadmrfndAmt,
            @Semantics.amount.currencyCode : 'cuky'
            advRfndAmt,
            @Semantics.amount.currencyCode : 'cuky'
            RfndAmt,
            @Semantics.amount.currencyCode : 'cuky'
            case when RfndAmt is not initial
            then (paidAmt + RfndAmt )
            else paidAmt
            end                          as recAMT,

            //            @Semantics.amount.currencyCode : 'cuky'
            //            case when paidAmt is not initial
            //            then ( (fbillValue - _con.NetAmt) - (paidAmt + RfndAmt ) )
            //            else (fbillValue - _con.NetAmt)
            //            end as DueAmt,

            @Semantics.amount.currencyCode : 'cuky'
            DueAmt,
            @Semantics.amount.currencyCode : 'cuky'
            packRate,
            mischeck,
            case when mischeck is not initial
            then 'Bill Generated'
            else 'Bill Not Generated'
            end                          as checkbill,
            cuky,
            Remarks,
            @Semantics.amount.currencyCode : 'cuky'
            _con.NetAmt                  as ConNetAmt,

            //            @Semantics.amount.currencyCode : 'cuky'
            //            case when _con.NetAmt is not initial
            //            then (fbillValue - _con.NetAmt)
            //            else fbillValue
            //            end         as Netvalue,
            _con
}
//where
//  status = 'FINAL'
