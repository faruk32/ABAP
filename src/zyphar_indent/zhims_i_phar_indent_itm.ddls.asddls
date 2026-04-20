@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of zphar_indent_item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_PHAR_INDENT_ITM
  as select from zphar_indent_itm
  association to parent ZHIMS_I_PHAR_INDENT_HDR as _parent on  $projection.Paitentid = _parent.Paitentid
                                                           and $projection.Indno     = _parent.Indno
                                                           and $projection.Admid     = _parent.Admid
{
  key paitentid       as Paitentid,
  key indno           as Indno,
  key admid           as Admid,
  key itemno          as Itemno,
      molecule        as Molecule,
      matnr,
      sfmolecule,
      location,
      quan_field      as QuanField,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      qty1            as Qty1,
      smatnr          as Smatnr,
      servpackage     as Servpackage,
      smatgrp         as Smatgrp,
      serflag,
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.createdAt: true
      zlastchanged    as Zlastchanged,
      _parent
}
