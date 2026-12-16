return {
  {
    "nvim-mini/mini.surround",
    opts = {
      custom_surroundings = require("config.punctuation").surroundings(),
      mappings = {
        add = "sa",
        delete = "sd",
        find = "sf",
        find_left = "sF",
        highlight = "sh",
        replace = "sr",
      },
      search_method = "cover_or_nearest",
    },
  },
}
