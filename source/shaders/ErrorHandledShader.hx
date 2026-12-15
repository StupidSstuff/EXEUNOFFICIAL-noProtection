package shaders;

import flixel.system.FlxAssets.FlxShader;
import flixel.addons.display.FlxRuntimeShader;
import lime.app.Application;
import openfl.display.Shader;

class ErrorHandledShader extends FlxShader implements IErrorHandler
{
	public var shaderName:String = '';
	public dynamic function onError(error:Dynamic):Void {}

	public function new(?shaderName:String)
	{
		this.shaderName = shaderName;
		super();
	}

	// OpenFL's fork reports shader compilation failures through a static hook
	// rather than the removed __createGLProgram override.
	static var _errorHookInstalled:Bool = installErrorHook();

	static function installErrorHook():Bool
	{
		Shader.onShaderError = function(errorMessage:String, shaderType:String):Void
		{
			ErrorHandledShader.crashSave('OpenFL ' + shaderType + ' shader', errorMessage, null);
		};
		return true;
	}

	public static function crashSave(shaderName:String, error:Dynamic, onError:Dynamic)
	{
		if (shaderName == null) shaderName = 'unnamed';
		var alertTitle:String = 'Error on Shader: "$shaderName"';

		trace(error);

		#if !debug
		var dateNow:String = Date.now().toString().replace(" ", "_").replace(":", "'");
		var crashDir:String = #if switch backend.SwitchStorage.LOGS #elseif mac backend.CoolUtil.userDataDir('crash/') #else './crash/' #end;
		var crashLogPath:String = crashDir + 'shader_${shaderName}_${dateNow}.txt';
		try
		{
			if (!FileSystem.exists(crashDir))
				FileSystem.createDirectory(crashDir);

			File.saveContent(crashLogPath, Std.string(error));
			Application.current.window.alert('Error log saved at: $crashLogPath', alertTitle);
		}
		catch (e)
		{
			trace(e);
			Application.current.window.alert('Couldn\'t save the error log, check the trace log instead.', alertTitle);
		}
		#else
		Application.current.window.alert('Error logs aren\'t created on debug builds, check the trace log instead.', alertTitle);
		#end

		if (onError != null)
			onError(error);
	}
}

class ErrorHandledRuntimeShader extends FlxRuntimeShader implements IErrorHandler
{
	public var shaderName:String = '';
	public dynamic function onError(error:Dynamic):Void {}

	public function new(?shaderName:String, ?fragmentSource:String, ?vertexSource:String)
	{
		this.shaderName = shaderName;
		super(fragmentSource, vertexSource);
	}
}

interface IErrorHandler
{
	public var shaderName:String;
	public dynamic function onError(error:Dynamic):Void;
}