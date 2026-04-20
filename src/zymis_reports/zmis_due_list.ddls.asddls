@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS Report : Due List'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity zmis_due_list
  as select distinct from ZMIS_DUE_LIST_C
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key AdmId,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key PatientId,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key ipdbill,
  key slno,
      EffDate,
      FullName,
      location,
      @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_PAT_STATUS', entity.element: 'text', distinctValues: true,useForValidation: true }]
      @Consumption.filter:{multipleSelections: true, selectionType: #SINGLE}
      @EndUserText.label: 'Admission Status'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      AdmStatus,
      TpaCorporate,
      AdmUnder,
      AdmUnder2,
      AdmUnder3,
      UnderDoc,
      PatImpression,
      PatType,
      @UI.hidden: true
      PayerCat,
      @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_PAYER_NAME', entity.element: 'text', distinctValues: true,useForValidation: true }]
      @Consumption.filter:{multipleSelections: true, selectionType: #SINGLE}
      @EndUserText.label: 'Payer'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      payer,
      PayerName,
      @UI.hidden: true
      BedNo,
      @ObjectModel.text.element:['BedNo']
      BedType,
      case when CurrBed is not initial
        then CurrBed
        else BedNo
        end                      as CurrentBed,
      @ObjectModel.text.element:['CurrentBed']
      case when currBedty is not initial
        then currBedty
        else BedType
        end                      as currentBed_ty,
      CurrBed,
      currBedty,
      Cuky,
      rcuky,
      @Semantics.amount.currencyCode: 'Cuky'
      SancAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      Inslimit,
      @Semantics.amount.currencyCode: 'Cuky'
      PackAmt,
      @Semantics.amount.currencyCode: 'Cuky'
            case when ( Deposit is not initial )
                  then  DueAmt + Deposit
                  else DueAmt
                  end as NetAmt,
                  
//              case when ( DueAmt is not initial )
//                  then  ( cast( Deposit as abap.dec( 13,2 ) ) + cast( DueAmt as abap.dec( 13,2 ) ) )
//                  else cast( Deposit as abap.dec( 13,2 ) )
//                  end as NetAmt,    

//      case when DueAmt is not initial
//      then (Deposit + DueAmt)  
//      else DueAmt
//      end  as  NetAmt,
      //      NetAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      Deposit,
      @Semantics.amount.currencyCode: 'Cuky'
      DueAmt
      //      case when Deposit is not initial
      //      then NetAmt - Deposit
      //      else NetAmt
      //      end as DueAmt

      //      _bill,
      //      _rcpt

}
where
  AdmStatus != 'FINAL'
