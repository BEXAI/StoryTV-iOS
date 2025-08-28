/**
 * Webpack Configuration for iOS Production Build
 * Optimized for iOS WebView integration and mobile performance
 */

const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');
const TerserPlugin = require('terser-webpack-plugin');

module.exports = {
  mode: 'production',
  entry: {
    main: './src/main.ts'
  },
  
  output: {
    path: path.resolve(__dirname, 'dist/ios'),
    filename: '[name].[contenthash].js',
    chunkFilename: '[name].[contenthash].chunk.js',
    publicPath: './',
    clean: true
  },

  resolve: {
    extensions: ['.ts', '.tsx', '.js', '.jsx'],
    alias: {
      '@': path.resolve(__dirname, 'src'),
      '@types': path.resolve(__dirname, 'src/types')
    }
  },

  module: {
    rules: [
      {
        test: /\.tsx?$/,
        use: [
          {
            loader: 'ts-loader',
            options: {
              configFile: 'tsconfig.ios.json',
              transpileOnly: false,
              compilerOptions: {
                sourceMap: false, // Disable source maps for iOS production
                declaration: false,
                removeComments: true
              }
            }
          }
        ],
        exclude: /node_modules/
      },
      {
        test: /\.css$/,
        use: [
          'style-loader',
          {
            loader: 'css-loader',
            options: {
              modules: false,
              sourceMap: false
            }
          },
          {
            loader: 'postcss-loader',
            options: {
              postcssOptions: {
                plugins: [
                  'autoprefixer',
                  'cssnano'
                ]
              }
            }
          }
        ]
      },
      {
        test: /\.(png|jpe?g|gif|svg|ico)$/i,
        type: 'asset',
        parser: {
          dataUrlCondition: {
            maxSize: 8 * 1024 // 8KB - inline small images
          }
        },
        generator: {
          filename: 'images/[name].[contenthash][ext]'
        }
      },
      {
        test: /\.(mp4|webm|ogg|mp3|wav|flac|aac)$/i,
        type: 'asset/resource',
        generator: {
          filename: 'media/[name].[contenthash][ext]'
        }
      },
      {
        test: /\.(woff|woff2|eot|ttf|otf)$/i,
        type: 'asset/resource',
        generator: {
          filename: 'fonts/[name].[contenthash][ext]'
        }
      }
    ]
  },

  optimization: {
    minimize: true,
    minimizer: [
      new TerserPlugin({
        terserOptions: {
          compress: {
            drop_console: true, // Remove console.log for production
            drop_debugger: true,
            pure_funcs: ['console.log', 'console.info', 'console.debug']
          },
          mangle: {
            safari10: true // iOS Safari compatibility
          },
          format: {
            comments: false,
            safari10: true
          }
        },
        extractComments: false
      })
    ],
    
    splitChunks: {
      chunks: 'all',
      minSize: 20000,
      maxSize: 244000, // Smaller chunks for mobile
      cacheGroups: {
        vendor: {
          test: /[\\/]node_modules[\\/]/,
          name: 'vendors',
          chunks: 'all',
          maxSize: 200000
        },
        app: {
          test: /[\\/]src[\\/]/,
          name: 'app',
          chunks: 'all',
          minChunks: 1
        }
      }
    },

    runtimeChunk: {
      name: 'runtime'
    }
  },

  plugins: [
    new HtmlWebpackPlugin({
      template: 'index.html',
      filename: 'index.html',
      inject: 'body',
      minify: {
        removeComments: true,
        collapseWhitespace: true,
        removeRedundantAttributes: true,
        useShortDoctype: true,
        removeEmptyAttributes: true,
        removeStyleLinkTypeAttributes: true,
        keepClosingSlash: true,
        minifyJS: true,
        minifyCSS: true,
        minifyURLs: true
      },
      // Add iOS-specific meta tags
      meta: {
        'viewport': 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, shrink-to-fit=no, viewport-fit=cover',
        'apple-mobile-web-app-capable': 'yes',
        'apple-mobile-web-app-status-bar-style': 'black-translucent',
        'apple-mobile-web-app-title': 'StoryTV',
        'format-detection': 'telephone=no'
      }
    })
  ],

  // iOS WebView specific configurations
  target: ['web', 'es5'], // iOS Safari compatibility
  
  performance: {
    maxAssetSize: 300000, // 300KB max asset size for mobile
    maxEntrypointSize: 300000,
    hints: 'warning'
  },

  stats: {
    colors: true,
    modules: false,
    chunks: false,
    chunkModules: false,
    optimizationBailout: true
  }
};