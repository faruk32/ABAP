@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS for Pharmacy Indent and Bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMIS_PHAR_INDENT_BILL
  as select from ZHIMS_I_PHAR_INDENT_ITM
  association [1] to ZVH_PHAR_HD_ITM as _bill on  $projection.Indno    = _bill.indentno
                                              and $projection.Molecule = _bill.moleculedes
{

  key Paitentid,
  key Indno, //1
  key Admid,
  key Itemno,
  key _bill.ItmNo                                                                           as Slno,
      Molecule, //2
      QuanField,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      Qty1, //3
      $session.user_timezone                                                                as timezones,
      _parent.Zcreatedat                                                                    as Zcreatedat, //4 //5
      tstmp_to_dats(_parent.Zcreatedat, $session.user_timezone , $session.client, 'NULL')   as indcdate,
      tstmp_to_tims(_parent.Zcreatedat, $session.user_timezone , $session.client, 'NULL')   as indctime,
      tstmp_to_dats( _bill.postingtmstmp, $session.user_timezone , $session.client, 'NULL') as billcdate,
      tstmp_to_tims( _bill.postingtmstmp, $session.user_timezone , $session.client, 'NULL') as billctime,

      _parent.Inddat,
      _parent.Indtime,
      _bill.ZpharBillNo, //6
      _bill.Drugdes, //7
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      _bill.Zqty,
      _bill.Zdate,
      _bill.ZeffTime,
      _bill.Postingdate                                                                     as Postingdate,
      _bill.Postingtime                                                                     as postingtime,
      _bill.postingtmstmp                                                                   as postinsts,

      _parent,
      _bill
}
