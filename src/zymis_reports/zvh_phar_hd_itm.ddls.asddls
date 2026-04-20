@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'help for Pharmacy Indent and Bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PHAR_HD_ITM
  as select from ZHIMS_I_PHAR_BILL
  association [1] to I_MaterialDocumentHeader_2 as _mat on $projection.MedMovDoc = _mat.MaterialDocument
{
  key ZpatientId,
  key ZpharBillNo,
  key AdmId,
  key Stlocation,
  key _drugItemIPD.ItmNo,
      MedMovDoc,
      indentno,
      //      ZcreatedAt,
      //      cast( case when ZcreatedAt is not initial
      //                           then  ZcreatedAt
      //                         else dats_tims_to_tstmp( Zdate,
      //                          ZeffTime,
      //                          abap_system_timezone( $session.client,'NULL' ),
      //                          $session.client,
      //                         'NULL' )  end as abp_creation_tstmpl ) as zcreatedat,
      Zdate,
      ZeffDate,
      ZeffTime,
      _drugItemIPD.moleculedes,
      _drugItemIPD.Drugdes,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      _drugItemIPD.Zqty,
      _drugItemIPD.QuanField,
      _mat.CreationDate                                                                               as Postingdate,
      _mat.CreationTime                                                                               as Postingtime,
      (dats_tims_to_tstmp( _mat.CreationDate, _mat.CreationTime, 'UTC' , $session.client, 'NULL'  ) ) as postingtmstmp,
      _drugItemIPD
      //      _mat
}
