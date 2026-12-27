object DM: TDM
  Height = 600
  Width = 820
  object ADOConnection1: TADOConnection
    ConnectionString = 
      'Provider=MSDASQL.1;Persist Security Info=False;Extended Properti' +
      'es="COLUMN_SIZE_S32=1;DATABASE=weapons_handbook;DB=weapons_handb' +
      'ook;DRIVER=MySQL ODBC 26.7 Unicode Driver;NO_SCHEMA=1;PORT=3306;' +
      'SERVER=127.0.0.1;UID=root;USER=root"'
    DefaultDatabase = 'weapons_handbook'
    LoginPrompt = False
    Left = 40
    Top = 24
  end
  object T_weapon_types: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'weapon_types'
    Left = 40
    Top = 96
  end
  object DS_T_weapon_types: TDataSource
    DataSet = T_weapon_types
    Left = 160
    Top = 96
  end
  object T_countries: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'countries'
    Left = 40
    Top = 152
  end
  object DS_T_countries: TDataSource
    DataSet = T_countries
    Left = 160
    Top = 152
  end
  object T_manufacturers: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'manufacturers'
    Left = 40
    Top = 208
  end
  object DS_T_manufacturers: TDataSource
    DataSet = T_manufacturers
    Left = 160
    Top = 208
  end
  object T_calibers: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'calibers'
    Left = 40
    Top = 264
  end
  object DS_T_calibers: TDataSource
    DataSet = T_calibers
    Left = 160
    Top = 264
  end
  object T_action_types: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'action_types'
    Left = 40
    Top = 320
  end
  object DS_T_action_types: TDataSource
    DataSet = T_action_types
    Left = 160
    Top = 320
  end
  object T_weapons: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'weapons'
    Left = 40
    Top = 376
  end
  object DS_T_weapons: TDataSource
    DataSet = T_weapons
    Left = 160
    Top = 376
  end
  object T_modifications: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'modifications'
    Left = 40
    Top = 432
  end
  object DS_T_modifications: TDataSource
    DataSet = T_modifications
    Left = 160
    Top = 432
  end
  object T_weapon_operators: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'weapon_operators'
    Left = 40
    Top = 488
  end
  object DS_T_weapon_operators: TDataSource
    DataSet = T_weapon_operators
    Left = 160
    Top = 488
  end
  object T_roles: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'roles'
    Left = 40
    Top = 544
  end
  object DS_T_roles: TDataSource
    DataSet = T_roles
    Left = 160
    Top = 544
  end
  object T_users: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'users'
    Left = 296
    Top = 96
  end
  object DS_T_users: TDataSource
    DataSet = T_users
    Left = 416
    Top = 96
  end
  object Q_Catalog: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_CatalogAfterScroll
    Parameters = <>
    SQL.Strings = (
      'SELECT * FROM view_weapons_catalog ORDER BY wName ASC')
    Left = 296
    Top = 168
  end
  object DS_Q_Catalog: TDataSource
    DataSet = Q_Catalog
    Left = 416
    Top = 168
  end
  object Q_Modifications: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT IDmod, IDweapon, modName, modYear, modChanges FROM modifications WHERE IDweapon = -1 ORDER BY modYear ASC')
    Left = 296
    Top = 224
  end
  object DS_Q_Modifications: TDataSource
    DataSet = Q_Modifications
    Left = 416
    Top = 224
  end
  object Q_Operators: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT IDweapon, IDcountry, cName, cCode, opStartYear, opEndYear, opStatus FROM view_weapon_operators WHERE IDweapon = -1 ORDER BY opStartYear ASC')
    Left = 296
    Top = 280
  end
  object DS_Q_Operators: TDataSource
    DataSet = Q_Operators
    Left = 416
    Top = 280
  end
  object Q_Manufacturers: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_ManufacturersAfterScroll
    Parameters = <>
    SQL.Strings = (
      'SELECT * FROM view_manufacturers ORDER BY mName ASC')
    Left = 296
    Top = 336
  end
  object DS_Q_Manufacturers: TDataSource
    DataSet = Q_Manufacturers
    Left = 416
    Top = 336
  end
  object Q_Users: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT * FROM view_users_roles ORDER BY IDuser ASC')
    Left = 296
    Top = 392
  end
  object DS_Q_Users: TDataSource
    DataSet = Q_Users
    Left = 416
    Top = 392
  end
  object Q_ChartByType: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT wtName, weaponCount, avgRangeM, avgWeightKg FROM view_chart_by_type ORDER BY weaponCount DESC')
    Left = 560
    Top = 96
  end
  object Q_ChartByCountry: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT cName, weaponCount FROM view_chart_by_country ORDER BY weaponCount DESC')
    Left = 560
    Top = 160
  end
  object Q_ChartByDecade: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT decadeLabel, decadeStart, weaponCount FROM view_chart_by_decade ORDER BY decadeStart ASC')
    Left = 560
    Top = 224
  end
  object Q_ChartRangeByType: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT wtName, avgRangeM FROM view_chart_by_type ORDER BY avgRangeM DESC')
    Left = 560
    Top = 288
  end
  object Q_ReportMfg: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT * FROM view_report_manufacturers ORDER BY weaponCount DESC, mName ASC')
    Left = 560
    Top = 352
  end
  object DS_Q_ReportMfg: TDataSource
    DataSet = Q_ReportMfg
    Left = 680
    Top = 352
  end
  object Q_Exec: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    Left = 560
    Top = 424
  end
  object T_weapon_images: TADOTable
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'weapon_images'
    Left = 296
    Top = 448
  end
  object DS_T_weapon_images: TDataSource
    DataSet = T_weapon_images
    Left = 416
    Top = 448
  end
  object Q_Images: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT IDimg, IDweapon, imgFilePath, imgCaption, imgSortOrder, imgIsPrimary FROM weapon_images WHERE IDweapon = -1 ORDER BY imgIsPrimary DESC, imgSortOrder ASC, IDimg ASC')
    Left = 296
    Top = 504
  end
  object DS_Q_Images: TDataSource
    DataSet = Q_Images
    Left = 416
    Top = 504
  end
  object Q_Lookup: TADOQuery
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    Left = 560
    Top = 488
  end
end
