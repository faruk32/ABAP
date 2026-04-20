@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help : Location'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@ObjectModel.resultSet.sizeCategory: # //For Dropdown
define view entity ZVH_MOLECULE_GRP // For Material Group
  as select from    zphar_mole_group                                          as _productgrp
    left outer join I_ProductStdVH                                            as _product on _productgrp.matnr = _product.Product
    left outer join I_ProductValuationAccounting_2                            as _price   on _productgrp.matnr = _price.Product
    left outer join I_Batch                                                   as _batch   on _productgrp.matnr = _batch.Material
    left outer join I_StockQuantityCurrentValue_2( P_DisplayCurrency: 'INR' ) as _Stock   on _productgrp.matnr = _Stock.Product
{

  key _productgrp.matnr              as Matnr,
  key _productgrp.sfmolecule         as Sfmolecule,
      _productgrp.maktx              as Maktx,
      _productgrp.moleculename       as Moleculename,
      _productgrp.moleculedes        as Moleculedes,
      _productgrp.productstatus      as Productstatus,
      @UI.hidden: true
      _productgrp.zcreatedby         as Zcreatedby,
      @UI.hidden: true
      _productgrp.zcreatedat         as Zcreatedat,
      @UI.hidden: true
      _productgrp.zchngdby           as Zchngdby,
      @UI.hidden: true
      _productgrp.zlcllastchanged    as Zlcllastchanged,
      @UI.hidden: true
      _productgrp.zlastchanged       as Zlastchanged,

      _product.Product               as product,
      @UI.hidden: true
      _product.ProductExternalID,
      @UI.hidden: true
      _product.ProductGroup,
      @UI.hidden: true
      _product.ProductType,
      @UI.hidden: true
      _product.AuthorizationGroup,
      @UI.hidden: true
      _price.Currency                as curr,
      @Semantics.amount.currencyCode: 'curr'
      _price.StandardPricePrevYear   as FuturePrice,
      _price.BaseUnit,
      _batch.Batch                   as Batch,

      _batch.ShelfLifeExpirationDate as ExpiryDt,
      @UI.hidden: true
      _batch.Material                as Material,
      _product._Text.ProductName     as Description,

      //      _custstatus.Customer_status                                    as CustomerStatus,
      _product._ProductType,
      _product._Text
      //            _batch,
      //            _price,
      //            _Stock

}

//where
//  //  _Stock($parameters.P_DisplayCurrency) = 'INR'
//  _product.ProductType = 'ZPHA'
