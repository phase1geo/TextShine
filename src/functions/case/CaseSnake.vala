/*
* Copyright (c) 2020-2026 (https://github.com/phase1geo/TextShine)
*
* This program is free software; you can redistribute it and/or
* modify it under the terms of the GNU General Public
* License as published by the Free Software Foundation; either
* version 2 of the License, or (at your option) any later version.
*
* This program is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
* General Public License for more details.
*
* You should have received a copy of the GNU General Public
* License along with this program; if not, write to the
* Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
* Boston, MA 02110-1301 USA
*
* Authored by: Trevor Williams <phase1geo@gmail.com>
*/

using Gtk;

public class CaseSnake : TextFunction {

  private static Regex _isl;
  private static Regex _isu;

  private bool _upper = false;

  //-------------------------------------------------------------
  // Constructor
  public CaseSnake( bool custom = false ) {
    base( "case-snake", custom );
    try {
      _isl = new Regex( """^(\p{Ll}|_)+$""" );
      _isu = new Regex( """^(\p{Lu}|_)+$""" );
    } catch( RegexError e ) {}
  }

  protected override string get_label0() {
    return( _( "Snake Case (%s)" ).printf( _upper ? _( "Uppercase" ) : _( "Lowercase" ) ) );
  }

  public override TextFunction copy( bool custom ) {
    var fn = new CaseSnake( custom );
    fn._upper = _upper;
    return( fn );
  }

  public override bool matches( TextFunction function ) {
    if( base.matches( function ) ) {
      var fn = (CaseSnake)function;
      return( fn._upper == _upper );
    }
    return( false );
  }

  public override bool settings_available() {
    return( true );
  }

  //-------------------------------------------------------------
  // Populates the given popover with the settings
  public override void add_settings( Grid grid ) {

    add_bool_setting( grid, 1, _( "Uppercase" ), _upper, (value) => {
      _upper = value;
      update_button_label();
    });

  }

  //-------------------------------------------------------------
  // Perform the transformation
  public override string transform_text( string original, int cursor_pos ) {
    string[] parts;
    string orig = original.down();
    if( CaseCamel.is_camel_case( original, out parts ) ) {
      orig = string.joinv( " ", parts );
    } else if( CaseKebab.is_kebab_case( original, out parts ) ) {
      orig = string.joinv( " ", parts );
    }
    orig = orig.replace( " ", "_" );
    return( _upper ? orig.up() : orig.down() );
  }

  //-------------------------------------------------------------
  // Returns true if the given string is in camel case; otherwise,
  // returns false.  If true is returned, the camel case string is
  // broken into its parts and returned for further processing.
  public static bool is_snake_case( string text, out string[] parts ) {
    parts = {};
    if( _isl.match( text ) || _isu.match( text ) ) {
      parts = text.down().split( "_" );
      return( true );
    }
    return( false );
  }

  public override Xml.Node* save() {
    Xml.Node* node = base.save();
    node->set_prop( "uppercase", _upper.to_string() );
    return( node );
  }

  public override void load( Xml.Node* node, TextFunctions functions, GlobalSettings settings ) {
    base.load( node, functions, settings );
    var u = node->get_prop( "uppercase" );
    if( u != null ) {
      _upper = bool.parse( u );
    }
    update_button_label();
  }

}
